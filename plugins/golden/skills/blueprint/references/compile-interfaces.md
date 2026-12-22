# Compile the interfaces

Before the owner approves the interfaces, prove that they compile. A signature that only reads well fails later, when tests are already written against it.

1. **Throwaway worktree** at TASKS `Base:`, outside the repo: `git worktree add --detach <tmp> <base>`. Dependencies as the project installs them there. The owner's checkout stays untouched.
2. Write the types, use cases and ports from §17 into the files §17 names, signatures exactly as in the SPEC, every body throwing NotImplemented. No logic, no tests.
3. Run the typecheck from §16; also build it if the language checks more at build time. Save the command and its output to `.scratch/<feature>/design/interfaces.txt`.
4. Read the errors:
   - **in the interface files**: the design is wrong. Fix §17 and run again until there are none;
   - **in existing code that calls a changed interface**: expected. Each such file must be in a package's file zone in TASKS, or the slicing has a gap. List them under §17;
   - **already there on the base**: note them, they are not yours.
5. Save what compiled: in the worktree `git add -N` the new files, then `git diff > <abs path>/.scratch/<feature>/design/interfaces.patch`. /build applies this patch, so what the owner approved is what gets built. Then `git worktree remove --force <tmp>`; it holds only these stubs.

Any later change to §17, before or at the approval, means this again.

- **Greenfield**: no project to compile in, so a scratch one in `<tmp>` with the compiler and the settings §16 chose. No install without the network or a permission you lack: say so.
- **No static types** (plain JavaScript, Ruby, untyped Python): load every interface file in the runtime and run the linter. It proves less; the approval page says so.
- **Could not compile**: the approval page says "interfaces not compiled: <why>" next to the interfaces. Never call them checked.
- **No domain interfaces** in the feature: skip, one line in §17.
