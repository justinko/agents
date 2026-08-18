# Agent skills

Personal agent skills. Clone this repo to `~/.agents` and any agent that loads `~/.agents/skills/` will pick them up.

```bash
git clone git@github.com:justinko/agents.git ~/.agents
```

## Skills

### pr-comment-triage

Triages review feedback on a pull request — human comments, bot findings, and failing CI raised in the discussion — verifies each claim against the actual code, and produces an ordered plan of the changes worth making. Replies on GitHub to every item it accepts, defers, or dismisses.

Invoke with `/pr-comment-triage`.
