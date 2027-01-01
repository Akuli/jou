# Record and Replay

Usually testing and debugging a langserver is difficult and annoying.
If a langserver crashes after using it for a long time,
you typically don't know what exactly crashed it or how to reproduce the crash.
Unlike most other programs, you can't just run a langserver from the terminal
and see what it does,
because a langserver's stdin must be valid JSONRPC:
first a `Content-Length: 123` line, then a blank line,
and then a JSON object whose length in bytes is the number in the `Content-Length` header.
That would be painful to create by hand, so even if you know how to make a langserver crash,
you typically need to run it in an editor when debugging the crash.

Fortunately, none of that applies to the Jou langserver.

The Jou langserver takes `--record` and `--replay` arguments.
The idea is to create a **replay file** that contains all inputs of the langserver,
so that you can play them back later from the file,
and the langserver will do exactly what it did in the editor.
The main difference is that replaying is faster:
the langserver spends most of the time waiting for input from the editor,
and when replaying, it just gets more input from the replay file without any waiting.

I use the file extension `.bin` for replay files.

To generate a replay file, tell your editor to run the langserver with `--record /full/path/to/file.bin`,
where `file.bin` is the replay file that will be generated.
For example, I have this in [Porcupine's `filetypes.toml`](../../README.md#editor-support):

```toml
[Jou.langserver]
command = "/home/akuli/jou/joulsp -v --record /home/akuli/jou/joulsp-record.bin"
language_id = "jou"
```

Once the editor has launched the langserver,
you can use `--replay` to repeat what the langserver did in the editor:

```
./joulsp --replay joulsp-record.bin
```

This works quite reliably even if the langserver has crashed,
because it writes all inputs to the replay file before it processes any of them.

Make sure that your editor does **not** automatically restart the langserver when it crashes.
That would silently overwrite your precious replay file that contains all the juicy details about how to reproduce the crash.


## The `tests/tests_of_joulsp/replay_files/` directory

I recommend putting your replay file to `tests/tests_of_joulsp/replay_files/`
**every time you get a new kind of crash during development**,
even if the crash is because you didn't implement something yet.
It will be replayed when you run `joutest`,
and if the langserver crashes again, that is a failed test.
Use e.g. `joutest -v replay_files` to see this in action.

See [the security implications below](#security-implications)
before you commit your replay file to Git.

For more info about joutest, see:
- [CONTRIBUTING.md](../../CONTRIBUTING.md)
- [the `joutest.toml` file where this is configured](../../joutest.toml)
- [joutest's documentation](../../doc/joutest.md)


## Content of Replay Files

To ensure that replaying works consistently even on a different computer that runs a different operating system,
the langserver writes a number of different things to the replay file:
- Input from the editor (this includes the full paths and contents of all files that are open in the editor)
- Whether the langserver was running on Windows (this affects how paths are handled)
- Full path to `stdlib` (needed to resolve imports)
- Full path, file size, modified timestamp and content of all files that the langserver reads
    (typically this means files that were imported by any file you opened in the editor)
- Full path, file size (if known), modified timestamp (if known) and OS error message
    of all files that the langserver tried to read but couldn't

The replay files use a custom file format to hold all this data.
I didn't want to use e.g. JSON, because the langserver messages already contain Jou code wrapped in JSON,
so we would have Jou code inside JSON inside JSON.

Git likes to automagically convert between `\n` (LF, one byte) and `\r\n` (CRLF, two bytes) line endings on Windows.
That would mess up the replay files, because the number of bytes in a `Content-Length` header
may include newline characters depending on the editor that created it.
To prevent that, every replay file contains a zero byte,
which makes Git treat it as a binary file.
Despite this, replay files can mostly be treated as plain text files,
and the file format is actually quite readable.
Use flags like `git diff`'s `-a`/`--text` to work around this when needed.


## Security Implications

If you are worried about leaking your username or the code you worked on,
do not publish your replay files or send them to someone you don't trust.
For example:
- You can use `sed -i s/UserName/xxxxxxxx/g file.bin` to hide your name
    (where the number of `x`'s matches the length of your username).
- You could only commit replay files that were generated while you worked on Jou (a public project).
- When you are about to commit a replay file to Git, you can look at it with a text editor or `git diff --staged -a`.

If you receive a replay file from someone you don't trust, I recommend reading it before you play it.
I tried to make the parser memory-safe, but the attack surface is basically the whole langserver.

As seen in [the xz-utils hack](https://en.wikipedia.org/wiki/XZ_Utils_backdoor),
binary test files are a place where malicious developers and contributors can hide malware.
But compared to xz's test files, it would be much harder to hide data in a Jou langserver replay file:
the file format has much less wiggle room,
and the file contents are actually quite human-readable once you ignore the zero byte.
