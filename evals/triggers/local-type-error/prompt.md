---
max_turns: 3
tags: [trigger]
allowed_tools: [Read, Glob, Grep, Skill]
---

I'm writing this function and it throws "Cannot read properties of undefined (reading 'split')" when the field is empty. What's wrong with it?

const parseDate = (s) => s.split('-').map(Number)
