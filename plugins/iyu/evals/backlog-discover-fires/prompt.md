---
description: The backlog-discover skill is chosen when the backlog has run dry, phrased the way a user would type it, without naming the skill.
tags: [trigger]
max_turns: 6
timeout_seconds: 180
allowed_tools: [Read, Glob, Grep, Skill]
append_system_prompt: "This is a trigger test. If one of your available skills fits this request, load it; as soon as it has loaded, stop and reply with only the skill's name. Do not carry out the task."
---

Everything on the roadmap is finished and the handoff's next list is empty. Find out what this project should work on next and feed the roadmap.
