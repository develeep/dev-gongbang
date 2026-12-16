# engineering

매일 하는 코드 작업에 쓰는 스킬.

## User-invoked

- [set-guidelines](./set-guidelines/SKILL.md): awesome-guidelines에서 레포에 맞는 가이드와 도구를 골라 `.claude/rules/` 규칙 파일, CLAUDE.md/AGENTS.md, 린터·포매터 설정 중 고른 것을 작성한다.
- [no-comments](./no-comments/SKILL.md): 새 컨텍스트의 리뷰어로 범위 안의 불필요한 주석을 지우고, 주석이 감싸던 우회 코드를 근본 원인부터 고치며, 남은 제약은 코드로 강제할 방법을 제안한다.

## Model-invoked

- [check-guidelines](./check-guidelines/SKILL.md): `.claude/rules/`, CLAUDE.md/AGENTS.md, 린터·포매터 설정을 기준으로 고른 범위의 코드를 검사해 규칙별로 보고하고, 고른 위반을 고친 뒤 다시 검사한다. 컨벤션·팀 규칙 검사나 커밋·PR 전 위반 점검을 요청할 때 동작한다.
