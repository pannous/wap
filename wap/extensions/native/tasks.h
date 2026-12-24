// The tasks of the program the native wap runs (lib/tasks.wap), a part of main.c. A task is a thread with a copy of the
// native wap's own program, its globals and its memory as the first task found them, which runs the program's module in
// a store of its own (run.wap task_module_ran). What a task is given, what it answers and what tasks share are bytes,
// which the program's module alone reads (lib/crossing.wap)
#include <pthread.h>
#include <signal.h>

enum { FEWEST_AT_ONCE = 4 };
#define UNANSWERED "the task ended without a value"
// bytes and their count before them, as a program reads and frees them (lib/foreign.wap c_counted_text)
typedef struct { int64_t count; char bytes[]; } Bytes;
typedef struct Task {
	struct Task* next;
	Bytes *given, *answer;
	bool done, failed;
	w2c_program program;
	struct w2c_wasi__snapshot__preview1 wasi;
} Task;
// a value every task reads and writes: a write counts its version on
typedef struct { Bytes* value; int64_t version; } Shared;

static pthread_mutex_t tasks_lock = PTHREAD_MUTEX_INITIALIZER;
static pthread_cond_t tasks_changed = PTHREAD_COND_INITIALIZER;
// how many shared values were written and tasks ended; how many threads work, the program's own one too: one that waits
// for a task or a change does not
static int64_t changes = 0;
static int working = 1;
// how many tasks started and have not ended, each holding its share of the memory, one that waits too
static int holding = 0;
// the tasks that wait for a thread, oldest first but for those another task waits for, and where the next one is put
static Task* waiting_first = NULL;
static Task** waiting_end = &waiting_first;
// what each task's copy starts as
static Task* first_copy = NULL;
static _Thread_local Task* own_task = NULL;

static Bytes* bytes_of(const char* bytes, int64_t count) {
	Bytes* made = malloc(sizeof *made + (size_t)count);
	made->count = count;
	memcpy(made->bytes, bytes, (size_t)count);
	return made;
}
static Bytes* bytes_again(const Bytes* from) { return bytes_of(from->bytes, from->count); }

int64_t wap_tasks_at_once(void) {
	long cores = sysconf(_SC_NPROCESSORS_ONLN);
	return cores < FEWEST_AT_ONCE ? FEWEST_AT_ONCE : cores;
}

static void program_copied(Task* to, w2c_program* from, const struct w2c_wasi__snapshot__preview1* wasi) {
	to->wasi = *wasi;
	to->wasi.program = &to->program;
	instantiate(&to->program, &to->wasi);
	globals_copied(&to->program, from);
	wasm_rt_memory_t* memory = to->wasi.memory = w2c_program_memory(&to->program);
	wasm_rt_grow_memory(memory, wasi->memory->pages - memory->pages);
	memcpy(memory->data, wasi->memory->data, wasi->memory->size);
}

static void tasks_begun(void);
static void change_told(void) {
	changes++;
	pthread_cond_broadcast(&tasks_changed);
}
static void* task_running(void* given) {
	Task* task = own_task = given;
	stack_t signals; // the runtime's own, which wasmtime may replace by a larger one
	wasm_rt_init_thread();
	sigaltstack(NULL, &signals);
	program_copied(task, &first_copy->program, &first_copy->wasi);
	running_wasi = &task->wasi;
	w2c_program_task_ran(&task->program);
	wasm2c_program_free(&task->program);
	sigaltstack(&signals, NULL);
	wasm_rt_free_thread();
	pthread_mutex_lock(&tasks_lock);
	task->done = true;
	working--;
	holding--;
	tasks_begun();
	change_told();
	pthread_mutex_unlock(&tasks_lock);
	return NULL;
}
// the waiting tasks started while their share of the memory is free; past it only one, and only when every thread waits,
// as what they wait for may be a task not started
static void tasks_begun(void) {
	while (waiting_first && (holding < wap_tasks_at_once() || !working)) {
		Task* task = waiting_first;
		pthread_attr_t attributes;
		pthread_t thread;
		pthread_attr_init(&attributes);
		pthread_attr_setstacksize(&attributes, PROGRAM_STACK_BYTES);
		pthread_attr_setdetachstate(&attributes, PTHREAD_CREATE_DETACHED);
		if (pthread_create(&thread, &attributes, task_running, task)) { fprintf(stderr, "wap: no thread for a task\n"); exit(1); }
		waiting_first = task->next;
		if (!waiting_first) waiting_end = &waiting_first;
		working++;
		holding++;
	}
}
// a task that waits for a thread is the next to start, as another waits for it and holds its memory till then
static void begun_next(Task* task) {
	if (!waiting_first || waiting_first == task) return;
	Task* before = waiting_first;
	while (before->next && before->next != task) before = before->next;
	if (!before->next) return;
	before->next = task->next;
	if (!task->next) waiting_end = &before->next;
	task->next = waiting_first;
	waiting_first = task;
}
// this thread waits until something changed
static void change_awaited(void) {
	working--;
	tasks_begun();
	// when no thread works, each that waits for a change learns that none will come
	if (!working) pthread_cond_broadcast(&tasks_changed);
	pthread_cond_wait(&tasks_changed, &tasks_lock);
	working++;
}

Task* wap_task_started(const char* given, int64_t count) {
	Task* task = calloc(1, sizeof *task);
	task->given = bytes_of(given, count);
	task->answer = bytes_of(UNANSWERED, strlen(UNANSWERED));
	task->failed = true;
	pthread_mutex_lock(&tasks_lock);
	if (!first_copy) {
		first_copy = calloc(1, sizeof *first_copy);
		program_copied(first_copy, running_wasi->program, running_wasi);
	}
	*waiting_end = task;
	waiting_end = &task->next;
	tasks_begun();
	pthread_mutex_unlock(&tasks_lock);
	return task;
}
Bytes* wap_task_given(void) { return bytes_again(own_task->given); }
static void task_answered(const char* answer, int64_t count, bool failed) {
	free(own_task->answer);
	own_task->answer = bytes_of(answer, count);
	own_task->failed = failed;
}
void wap_task_answered(const char* answer, int64_t count) { task_answered(answer, count, false); }
void wap_task_raised(const char* message) { task_answered(message, (int64_t)strlen(message), true); }
// waits for the task's end: whether it failed, its answer then the error's text
int64_t wap_task_failed(Task* task) {
	pthread_mutex_lock(&tasks_lock);
	begun_next(task);
	while (!task->done) change_awaited();
	pthread_mutex_unlock(&tasks_lock);
	return task->failed;
}
Bytes* wap_task_answer(Task* task) { return bytes_again(task->answer); }

Shared* wap_shared_made(const char* value, int64_t count) {
	Shared* shared = calloc(1, sizeof *shared);
	shared->value = bytes_of(value, count);
	return shared;
}
int64_t wap_shared_version(Shared* shared) {
	pthread_mutex_lock(&tasks_lock);
	int64_t version = shared->version;
	pthread_mutex_unlock(&tasks_lock);
	return version;
}
Bytes* wap_shared_value(Shared* shared) {
	pthread_mutex_lock(&tasks_lock);
	Bytes* value = bytes_again(shared->value);
	pthread_mutex_unlock(&tasks_lock);
	return value;
}
// the value written if it still has that version: whether it had
int64_t wap_shared_written(Shared* shared, int64_t version, const char* value, int64_t count) {
	pthread_mutex_lock(&tasks_lock);
	bool same = shared->version == version;
	if (same) {
		free(shared->value);
		shared->value = bytes_of(value, count);
		shared->version++;
		change_told();
	}
	pthread_mutex_unlock(&tasks_lock);
	return same;
}
int64_t wap_changes(void) {
	pthread_mutex_lock(&tasks_lock);
	int64_t seen = changes;
	pthread_mutex_unlock(&tasks_lock);
	return seen;
}
// waits until something changed since: whether it did, no when no thread is left to change anything
int64_t wap_changed_since(int64_t seen) {
	pthread_mutex_lock(&tasks_lock);
	while (changes == seen && working > 1) change_awaited();
	bool changed = changes != seen;
	pthread_mutex_unlock(&tasks_lock);
	return changed;
}
