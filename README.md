# iyi-bot

An agent for your terminal, on your own API key. It runs commands, reads and edits files, and hands
independent parts of a job to helpers that work side by side. Written in
[iyi](https://github.com/iyilang/iyi) on [iygent](https://github.com/tuntii/iygent).

```
iyi-bot "why does the build fail?"     one job
iyi-bot                                a conversation
```

## Build

Clone `iygent` next to this repository, then:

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

## What it asks first

Commands, writes, edits, and reads outside the directory you started it in: `y` once, `a` always for
that tool, anything else no. Helpers ask too. `--yes` turns the questions off.

This is a question and not a sandbox: a command you allow can do whatever you can. What it reads and
what commands print goes to the provider you chose. Commands do not see the API keys above.

## Test

```
iyi test test
```

No key needed. Apache-2.0
