# How myterm works

Everything is in one bash file, `bin/myterm`. One file can be installed with
`curl`, copied to a server or read in one sitting. `myterm_configure` and
`myterm_config` are links to it.

## Opening a window

1. `main` reads the options and the host's settings.
2. `build_chain` lists installed terminals that can draw on this display: the
   chosen one, then configured fallbacks, then terminals that draw with the CPU,
   then the rest. CPU terminals come early because most failures are GPU
   driver problems, which other GPU terminals would share.
3. `launch` writes a job directory: the command (NUL-separated, so no quoting is
   needed), the working directory, options and warnings.
4. `try_term` starts `myterm --__supervise JOB` in a new session. That starts the
   terminal, which runs `myterm --__run JOB` in its window.
5. `run_job` creates `started`, shows warnings and runs the command.

`launch` waits for `started`. An exit code or an open window proves little: some
terminals exit at once and let a server open the window, and others open a window
that never runs anything.

### Never twice

A terminal can wake up after myterm has given up on it. Both sides therefore run
`mkdir JOB/claim`, which only one of them can win. If the launcher wins, a late
window exits without running the command.

### Job directory

It is `$XDG_RUNTIME_DIR/myterm/job.*`, readable only by the user.

| File | Written by | Meaning |
|---|---|---|
| `cmd` `cwd` `opts` `warnings` | launcher | what to run |
| `argv` `term` `render` | launcher | the terminal being tried |
| `termpid` `exit` | supervisor | terminal process and its exit status |
| `claim` | launcher or runner | who owns the job |
| `started` `pid` `status` | runner | progress and result |
| `rc_expected` `rc_ok` | runner | whether shell startup files completed |

Finished jobs are removed by a later launch.

## Crashes

The supervisor stays as long as its terminal. If the terminal dies from SIGSEGV,
SIGABRT or similar, it adds a line to the health file:

- A GPU crash in the last 30 days: `auto` drawing uses software.
- Two failed starts, or two crashes while drawing with the CPU, in a day: the terminal is tried last.
- A successful start clears earlier failed starts.

`LIBGL_ALWAYS_SOFTWARE` is removed again inside the window, so programs started
there can use the GPU.

## Shell startup files

Commands run through `bash -ic`, so `PATH` and aliases from `~/.bashrc` work even
from a window manager. The first thing that shell does after its startup files
is create `rc_ok`. If the shell is gone within three seconds and `rc_ok` is
missing, the files ended it, and the command runs in a clean shell instead.

## Files

| Path | Content |
|---|---|
| `~/.config/myterm/hosts/HOST.conf` | settings, `key=value`; parsed, never executed |
| `~/.local/state/myterm/HOST/` | `health` and `log` |
| `~/.local/share/myterm/backups/` | backups |

Settings are per host because home directories are often synced between machines
that have different terminals and GPUs.

## Imports

An archive may come from someone else, so absolute paths, `..`, links and special
files are refused, and only paths listed for a known terminal are copied.
A terminal's settings can still name programs to run. Import only files you trust.

## Adding a terminal

Add it to `ALL_TERMS`, `T_NOTE` and `build_argv`. If it draws with the GPU, add it
to `uses_gpu`; if not, consider `SAFE_TERMS`. Add its settings to `term_files`.

Settings tools are rows in `config_tools`. A tool that has to be installed also
needs an entry in `tool_info` and `tool_install_options`. Run it before adding it.

## Tests

`tests/run.sh` uses fake terminals that fail, hang, wake up late or crash. It opens
no windows and uses a temporary home directory. It needs Python 3.
