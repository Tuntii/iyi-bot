# iyi-bot

An agent for your terminal, on your own API key. It runs commands, reads and edits files, and hands
independent parts of a job to helpers that work side by side. Written in
[iyi](https://github.com/iyilang/iyi) on [iygent](https://github.com/tuntii/iygent).

```
iyi-bot "why does the build fail?"     one job
iyi-bot                                a conversation
```

## Build

```
iyi build --release iyi_bot.iyi -o iyi-bot
```

## Model

`--model PROVIDER:MODEL`, or `IYI_BOT_MODEL`:

| | Key |
|---|---|
| `claude:claude-opus-5-6` (default) | `ANTHROPIC_API_KEY` |
| `openai:MODEL` | `OPENAI_API_KEY` |
| `openrouter:VENDOR/MODEL` | `OPENROUTER_API_KEY` |

With the default model, a request its safety check declines is answered by another Claude model
(`fallbacks`). Claude Opus 5.6 needs an organization that allows 30-day data retention.

## More tools

`--mcp URL` adds the tools of an MCP server (Streamable HTTP), for example one that drives a browser:

```
IYI_BOT_MCP_TOKEN=... iyi-bot --mcp http://localhost:3101/mcp "open the browser and find ..."
```

If the server answers with screenshots, the model has to be one that sees pictures. Each one stays in the conversation and is paid for
again each turn, so give it one job at a time.

## What it asks first

Commands, writes, edits and MCP tools: `y` once, `a` always for that tool, anything else no. Reads run
without a question in the directory you started it in, except for hidden files and folders (`.env`,
`.git`) and files named like keys, tokens or passwords. Those, and every file outside, are asked about each
time, for writes and edits too, even after `a`. Started in your home directory, it asks about every file.
Helpers ask too. `--yes` turns all the questions off.

This is a question and not a sandbox: a secret in a file with an ordinary name is read like any other,
and a command you allow can do whatever you can. What it reads and what commands print goes to the
provider you chose. The API keys above and the MCP token are left out of the environment of the commands it starts.

## Test

```
iyi test test
```

No key needed. Apache-2.0

Working on a project of your own? Show it on [r/ForgeYourProject](https://www.reddit.com/r/ForgeYourProject).
