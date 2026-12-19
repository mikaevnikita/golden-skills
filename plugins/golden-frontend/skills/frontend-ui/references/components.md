# Components, props, state: examples

Examples in React with TypeScript. The rules in SKILL.md are framework-neutral; translate the shapes into the project's own framework (slots in Vue and Svelte, content projection in Angular, and so on).

## Composition over configuration

```tsx
// Composed: the caller decides the content
<Card>
  <CardHeader>
    <CardTitle>Tasks</CardTitle>
  </CardHeader>
  <CardBody>
    <TaskList tasks={tasks} onToggle={toggle} />
  </CardBody>
</Card>

// Configured: every new need is another prop
<Card
  title="Tasks"
  headerVariant="large"
  bodyPadding="md"
  content={<TaskList tasks={tasks} onToggle={toggle} />}
/>
```

## One job

```tsx
export function TaskItem({ task, onToggle, onDelete }: TaskItemProps) {
  return (
    <li className="flex items-center gap-3 p-3">
      <Checkbox checked={task.done} onChange={() => onToggle(task.id)} label={task.title} />
      <Button variant="ghost" size="sm" onClick={() => onDelete(task.id)}>
        Delete
      </Button>
    </li>
  );
}
```

## Loading data separate from showing it

```tsx
// Picks the state; knows about the network
export function TaskListScreen() {
  const { tasks, isLoading, error, refetch, toggleTask, deleteTask } = useTasks();

  if (isLoading) return <TaskListSkeleton />;
  if (error) return <ErrorState message="Could not load tasks" onRetry={refetch} />;
  if (tasks.length === 0) return <EmptyState message="No tasks yet" action={<CreateTaskButton />} />;

  return <TaskList tasks={tasks} onToggle={toggleTask} onDelete={deleteTask} />;
}

// Renders; knows nothing about where the data came from
export function TaskList({ tasks, onToggle, onDelete }: TaskListProps) {
  return (
    <ul className="divide-y">
      {tasks.map((t) => (
        <TaskItem key={t.id} task={t} onToggle={onToggle} onDelete={onDelete} />
      ))}
    </ul>
  );
}
```

The view (`TaskList`) renders from plain props, so a component test or a story needs no network.

## Props that are hard to misuse

```tsx
// Contradictory flags: primary + danger + link, 8 combinations
type ButtonProps = { primary?: boolean; danger?: boolean; link?: boolean };

// One variant: only real looks exist
type ButtonProps = { variant: 'primary' | 'secondary' | 'danger' | 'ghost' };
```

```tsx
// State as flags: isLoading and error both set is representable
type PanelProps = { isLoading: boolean; error?: string; data?: Report };

// State as a variant: each case carries exactly what it needs
type PanelProps = {
  state:
    | { kind: 'loading' }
    | { kind: 'error'; message: string; onRetry: () => void }
    | { kind: 'ready'; data: Report };
};
```

```tsx
// Named by what the parent will do: the child knows the parent's business
<TaskItem deleteTaskFromServer={...} />

// Named by what happened: the parent decides
<TaskItem onDelete={(id) => ...} />
```

Controlled or uncontrolled, not both: either `value` + `onChange` from the parent, or `defaultValue` and the component owns it. A component that accepts `value` and also keeps its own copy drifts out of sync.

## The state ladder, concretely

| Rung | React examples | Holds |
|---|---|---|
| local | `useState`, `useReducer` | open/closed, input text, hover |
| lifted | state in the nearest common parent | selection shared by a list and a detail pane |
| context | `createContext` | theme, current user, locale |
| URL | search params, route params | filters, sort, page, active tab |
| server state | TanStack Query, SWR, RTK Query, the framework's loader | anything that lives on the server |
| global store | Zustand, Redux, Jotai | complex client state used across distant parts of the app |

Use whichever tool the project already has on each rung.

Optimistic update with the server-state tool, rolled back on error:

```tsx
function useToggleTask() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: toggleTask,
    onMutate: async (taskId: TaskId) => {
      await queryClient.cancelQueries({ queryKey: ['tasks'] });
      const previous = queryClient.getQueryData<Task[]>(['tasks']);
      queryClient.setQueryData<Task[]>(['tasks'], (old = []) =>
        old.map((t) => (t.id === taskId ? { ...t, done: !t.done } : t)),
      );
      return { previous };
    },
    onError: (_err, _taskId, ctx) => queryClient.setQueryData(['tasks'], ctx?.previous),
    onSettled: () => queryClient.invalidateQueries({ queryKey: ['tasks'] }),
  });
}
```

## The basics

```tsx
<button type="button" onClick={save}>Save</button>   // takes focus, Enter and Space
<div onClick={save}>Save</div>                       // takes neither

<label htmlFor="email">Email</label>
<input id="email" type="email" />
```
