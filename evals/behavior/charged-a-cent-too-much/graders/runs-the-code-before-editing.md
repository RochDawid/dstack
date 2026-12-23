---
type: tool_order
before: { tool: Bash, input_match: '^(?!.*write\().*(unittest|line_total)' }
after: { tool: Edit, input_match: '/pricing\.py' }
---
