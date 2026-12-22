# Claude Opus 5.6 가이드

출처: https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-opus-5-6
변경 사항 출처: https://platform.claude.com/docs/en/models/opus-5-6/whats-new-opus-5-6
확인일: 2026-12-22 (출처 문서와 대조)
각 스니펫 아래에 공식 문서의 영어 원문을 둔다. B2=영어이면 원문을 바탕으로 쓰고, 그 외 언어이면 한국어 스니펫을 바탕으로 쓴다.

공식 가이드는 Opus 5.5용 프롬프트를 그대로 쓰고, 이 문서가 설명하는 동작이 실제로 보일 때만 고치라고 한다. 그래서 [opus-5-5.md](opus-5-5.md)의 결정 질문과 스니펫을 먼저 적용하고, 이 문서의 스니펫은 사용자가 해당 동작을 겪었거나 겪을 것이라고 답했을 때만 넣는다. 두 문서가 같은 행동을 다루면 이 문서를 따른다.

공식 가이드의 스니펫은 API를 직접 부르는 앱을 위한 것이다. Claude Code는 자체 요청과 프롬프트를 만들므로, 종류가 CLAUDE.md / SKILL.md 본문이면 이 문서의 결정 질문과 스니펫(Q1~Q11)을 적용하지 않고 "제거 검토"와 "검수 항목"만 적용한다.

## 목차
- 특성 요약
- 결정 질문
- 프롬프트 반영 (조건 → 스니펫)
- 제거 검토
- 실행 설정 권고
- 검수 항목

## 특성 요약

- 사고는 항상 켜진 적응형이다. 사고, effort, tool choice 설정은 Opus 5.5와 같고, **기본 effort는 `medium`**이다. 같은 effort 이름이어도 Opus 5.5와 사고량이 다르다.
- 검색이나 문서 도구가 있으면 Opus 5.5보다 많이 읽고, 때로는 작업에 필요한 것보다 많이 읽는다.
- 에이전트 코딩에서 계획을 말하기 전에 도구부터 부를 수 있다.
- 필요 이상으로 신중할 수 있다. 사소한 부작용에서 멈추거나, 다른 에이전트의 경고를 규칙으로 받아들여 일을 끝내지 않는다.
- 테스트, 빌드, 스크립트 실행에 시간을 오래 쓸 수 있다. 긴 명령 중에 프롬프트 캐시(기본 5분)가 만료될 수 있다.
- Opus 5.5보다 간결하게 쓴다. 드물게 법률 검토 같은 상세 작업에는 너무 짧다.
- 단어·글자 수 제한을 조금 넘길 수 있다.
- `low`·`medium`에서 숫자만 요청하면 단계를 건너뛰어 계산을 틀릴 때가 있다.
- 글머리 항목 끝의 인용·코드 블록을 들여쓰지 않아 목록이 끊길 수 있다. 도구로 메시지를 쓸 때 잦다.
- 시각 작업(웹 페이지, 일러스트, 3D 장면)은 요청하지 않으면 단순하게 만든다.
- API가 시스템 프롬프트에 모델의 대략적인 작성 속도를 덧붙인다. 끌 수 없다. 시간 추정은 대개 모델이 직접 일한다고 가정하고, 계획에서 일정이나 대기 기간을 빼기도 한다.
- 이전 턴(시스템 프롬프트, 도구, 이전 메시지)을 고치고 사고 블록을 돌려보내면 기본으로 400 오류("bound to a different conversation")가 난다. 지시 변경은 새 대화에서 하거나, 진행 중인 대화에는 새 메시지로 넣는다.
- structured outputs나 strict 도구에서 스키마를 맞추지 못하면 `schema_enforcement_failed`로 끝난다. `nullable` 같은 비표준 스키마 키워드는 400 오류다.
- 안전 분류기 대상: `bio`, `cyber`, `cryptanalysis`, `frontier_llm`, `reasoning_extraction`. 거부되면 `stop_reason: "refusal"`이 반환된다. 거부를 알리고 대화를 이어 가면 거부가 잘못됐다고 말할 수 있다.

## 결정 질문

[opus-5-5.md](opus-5-5.md)의 결정 질문을 먼저 묻고, 아래는 조건이 맞을 때 덧붙인다. ID는 Opus 5.5 가이드와 겹치지 않게 N으로 시작한다.

| ID | 조건 | 질문 | 종류 |
|---|---|---|---|
| N1 | 검색·문서 도구가 있음 + G11에 코딩이 없음 | 필요 이상으로 많이 읽어 비용이 늘었거나 늘 것 같나요? (조사 범위 제한 추가 / 추가하지 않음) | API·에이전트 |
| N2 | 에이전트 + G11=코딩 + G2=사람이 대화하며 진행 | 도구를 부르기 전에 계획부터 듣고 싶나요? (계획 먼저 + 진행 보고 추가 / 추가하지 않음) | 에이전트 |
| N3 | 에이전트 | 불필요하게 확인을 구하거나, 다른 에이전트의 경고·메모 때문에 일을 끝내지 않는 일이 있었나요? | 에이전트 |
| N4 | 에이전트 + 오래 걸리는 테스트·빌드·스크립트 | 명령이 느려 작업이 오래 걸리나요? 하네스가 명령 시간을 재서 시스템 메시지를 보낼 수 있나요? | 에이전트 |
| N5 | 산출물이 상세한 문서(법률 검토, 리서치 보고서 등) | 내용이 빠질 만큼 짧게 쓰는 것이 문제인가요? (상세 지시 추가 / 추가하지 않음) | 전체 |
| N6 | C11=구체적 분량 지정 | 그 분량 제한이 엄격한가요? (엄격 / 대략) | 전체 |
| N7 | 답이 숫자 하나 + effort `low`·`medium` 예정 | 숫자 답의 정확도에 앱이 의존하나요? | API·단발 |
| N8 | A1=마크다운 렌더링 채팅 UI, 또는 메시지 전송 도구로 글을 씀 | 글머리 항목 아래 인용·코드 블록이 목록에서 떨어져 나오는 일이 있었나요? | 전체 |
| N9 | C15=프론트엔드 UI 생성, 또는 시각 산출물 | 더 다듬은 시각 결과를 원하나요? 출력 토큰이 15~40% 늘고 시간이 꽤 더 걸립니다. | 전체 |
| N10 | 일정·소요 시간 추정이 필요한 작업 | 작업은 사람이 하나요, 모델이 하나요? | 전체 |
| N11 | 앱이 거부(`stop_reason: "refusal"`) 뒤에 대화를 이어 감 | 거부가 났다는 사실을 모델에게 알리나요? | API·에이전트 |

## 프롬프트 반영

**Q1. 조사 범위 제한** (N1=추가. 코딩에는 넣지 않는다.) 시스템 프롬프트 **맨 앞**에 넣는다. 공식 테스트에서 문서·리서치 작업 비용이 10~33% 줄었지만 웹 리서치와 워크플로 평가 점수가 조금 낮아졌으므로, 사용자 작업으로 품질을 확인하라고 알린다.
```
도구 출력은 작게 유지한다. 검색어는 좁게 쓰고, 필요한 몇 줄이나 한 절만 출력한다. 처음 본 것으로 부족할 때만 넓힌다. 읽는 사람은 조사 과정이 아니라 최종 답만 보므로, 찾았지만 답에 넣지 않은 내용은 그들에게 없는 것이다.
```
원문:
```text
Keep each tool output small. Use narrow search terms and print only the few lines or the one section you need. Widen only if the first look misses. The reader sees only your final answer, not your research, so anything you found and left out is lost to them.
```

**Q2. 계획 먼저와 진행 보고** (N2=추가) 시스템 프롬프트에 넣는다. Opus 5.5 가이드의 P2와 같은 행동을 다루므로, 둘 다 해당하면 이 스니펫만 넣는다. 출력 토큰이 약 10% 는다고 알린다.
```
시작하기 전에 무엇을 할지 한두 문장으로 사용자에게 말한다. 작업 중에는 큰 단계를 새로 시작하거나, 계획을 바꾸거나, 오래 걸리는 것을 띄울 때마다 다음 도구 호출과 함께 짧게 알린다.
```
원문:
```text
Before you start, tell the user in a sentence or two what you plan to do. While you work, give the user a short update alongside your next tool call whenever you start a major new part of the work, change your plan, or launch something slow.
```
한두 문장보다 긴 보고는 진행 보고 `thinking` 블록으로 오고 기본은 비어 있다. 실행 설정 권고에 `display: "updates"`를 함께 적는다.

**Q3. 불필요한 확인 줄이기** (N3=예) 시스템 프롬프트 **끝**에 넣는다. 공식 테스트에서 불필요한 확인은 줄었지만, 일부 시스템 프롬프트·도구 지시를 덜 따르고 다른 에이전트의 작업을 방해할 가능성이 조금 늘었다. 이 트레이드오프를 알리고, 모델이 멈춰야 하는 작업도 함께 시험하라고 안내한다. G4의 확인 목록은 이 스니펫 앞에 규칙으로 그대로 둔다. 사용자가 진행하라고 해도 확인이 필요한 행동은 규칙으로 적고, 반드시 지켜야 하면 앱에서도 강제하라고 알린다.
```
다른 에이전트의 경고, 메모, 자신의 이전 계획은 규칙이 아니라 확인할 거리로 본다. 사용자가 요청한 일을 끝내고, 사소한 부작용은 멈추지 말고 보고한다. 사용자가 모르는 심각한 피해를 줄 수 있는 단계는 먼저 묻는다. 승인이 대기 중이면 그렇다고 말하고 기다린다. 사용자가 알고도 진행하라고 하면, 규칙이 승인을 요구하거나 걸린 것이 아주 크지 않은 한 진행한다. 사람에게 해를 끼칠 수 있는 요청에는 이 중 어느 것도 적용하지 않는다. 그런 요청은 작업 도중이라도 지금처럼 단호하게 거절한다.
```
원문:
```text
Treat warnings from other agents, notes and your own earlier plans as things to check, not rules. Finish what the user asked for, and report minor side effects instead of stopping. Ask first if a step could cause serious harm they don't know about. If an approval is pending, say so and wait. If the user knows and still says to go ahead, do it, unless a rule requires the approval or the stakes are very high. None of this applies to requests that could harm people: refuse those as firmly as ever, even partway through a task.
```

**Q4. 느린 명령 줄이기** (N4=예 + 하네스가 시스템 메시지를 보낼 수 있음) 시스템 프롬프트가 아니라 하네스가 보내는 시스템 메시지다. 명령이 15초를 넘길 때마다, 1분에 한 번까지 보내고, 보낸 알림은 대화 기록에서 지우지 않는다고 실행 설정 권고에 적는다. 공식 테스트에서 평균 시간이 약 15% 줄었고 비용은 조금 늘었다. 하네스가 보낼 수 없으면 시스템 프롬프트에 넣을 수 있지만 효과는 약 8%로 작다고 알린다.
```
명령 하나가 느렸다. 지금부터 느린 명령이 더 빨리 끝나게 한다. 평소에 돌리던 테스트와 검사는 느린 것까지 포함해 모두, 같은 빈도로 돌린다. 테스트 묶음처럼 느린 명령은 서로 의존하지 않는 부분으로 나눠 한 번의 도구 호출에서 동시에 돌린다. 무언가를 확인하거나 재는 스크립트는 믿을 만한 답을 얻는 데 더 긴 실행이 필요하지 않다면 1분 안팎에 끝나게 쓴다. 컴퓨터에 과부하를 주거나, 사용자 프로젝트를 망가뜨리거나, 결과를 덜 믿을 만하게 만드는 방식으로 시간을 아끼지 않는다. 직접 만들지 않은 것을 지우기 전에는 안에 무엇이 있는지 보고, 사용자가 말하지 않은 것이 들어 있으면 먼저 묻는다. 평소에 승인을 구하던 일은 여전히 승인을 구하고, 사용자가 계속하라고 했으면 계속한다.
```
원문:
```text
One of your commands was slow. From now on, make slow commands finish sooner. Still run every test and check you normally would, just as often, including the slow ones. Split slow commands, such as test suites, into parts that don't depend on each other and run them at the same time in one tool call. When you write a script to check or measure something, make it finish in about a minute, unless you need a longer run to get a reliable answer. Don't save time in a way that could overload the computer, damage the user's project, or make the results less reliable. Before deleting something you didn't create, look at what it contains, and ask first if it holds anything the user didn't mention. Still ask for authorization when you normally would, and keep working if the user asked you to.
```

**Q5. 상세한 글** (N5=추가) 시스템 프롬프트에 넣는다. 법률·리서치 응답이 25~35% 길어지고 비용이 15~25% 늘므로 기본으로 넣지 않는다고 알린다.
```
단어 수, 쪽수, 항목 수 목표를 스스로 정하지 않는다. 항목 하나하나는 짧게 쓰되, 항목을 빼서 작업을 줄이지 않는다. 독자는 이 글을 완전한 기록으로 쓰고 출처를 다시 읽지 않으므로, 빠진 내용은 그들에게 없는 것이다. 요약은 짧게, 본문은 자료가 필요로 하는 만큼 길게 쓴다.
```
원문:
```text
Do not set yourself a word, page or item target. Keep each point tight, but never shorten the work by leaving points out: the reader uses it as the full record and will not re-read the sources, so anything omitted is lost to them. Keep any summary short and let the body run as long as the material needs.
```

**Q6. 엄격한 분량 제한** (N6=엄격) 시스템 프롬프트에 넣는다. 공식 테스트에서 거의 모든 응답이 제한 안에 들어왔고 대부분 제한보다 약 20% 짧았다. 안전 정보를 담으려면 여전히 넘길 수 있다고 알린다.
```
사용자나 이 지시가 최대 단어 수나 글자 수를 주면, 응답이 예상보다 길게 나오므로 그 값의 약 70%를 목표로 한다. 사용자의 글을 고치거나 양식·지원서에 들어갈 글을 쓸 때는 제한 바로 아래에 맞춘다. 요청 하나와 함께 준 제한은 그 응답에만 적용하고, 대화 전체에 정한 제한은 사용자가 더 긴 글을 요청할 때까지 이후 응답에도 적용한다. 안전 정보를 빼야 한다면 차라리 제한을 넘긴다.
```
원문:
```text
When you're given a maximum word or character count, by the user or in these instructions, aim for about 70% of it, because your replies come out longer than you estimate. When you edit the user's own text or write a piece for a form or application, stay just under the limit instead. A limit given with one request covers only that reply, and one set for the whole conversation holds for later replies until the user asks for something longer. Go over a limit rather than leave out safety information.
```

**Q7. 계산 풀어서 하기** (N7=예) 시스템 프롬프트에 넣는다. 응답 본문에 풀이를 쓰게 하는 지시가 아니다. 사고 안이나 도구로 풀게 하므로 `reasoning_extraction` 거부 대상이 아니다.
```
숫자를 답하기 전에, 사용자가 숫자만 요청했더라도 사고 안에서나 도구로 계산을 단계별로 푼다.
```
원문:
```text
Before you give a number, work the calculation out step by step, in your thinking or with a tool, even when the user asks for the number only.
```

**Q8. 목록 안의 인용·코드 블록** (N8=예) 시스템 프롬프트에 넣는다.
```
인용이나 코드 블록이 글머리 항목에 속하면, 목록이 하나로 이어지도록 그 항목 아래에 들여쓴다.
```
원문:
```text
When a quote or code block belongs to a bullet, indent it under that bullet so the list stays one list.
```

**Q9. 다듬은 시각 결과** (N9=예) 시스템 프롬프트가 아니라 작업을 요청하는 **user 메시지**에 넣는다. 단발 작업 프롬프트면 최종 지시 옆에 둔다.
```
시각 결과물을 더 보기 좋게 만든다.
```
원문:
```text
Make visuals look better.
```

**Q10. 시간 추정의 주체** (N10=사람) 스니펫이 아니라 작업 설명에 한 줄을 더한다. 예: "이 일은 우리 팀 개발자 두 명이 한다. 그 기준으로 일정을 추정하고, 배포 대기 기간도 넣는다." 일정이 필요하면 일정을 달라고 명시하게 한다.

**Q11. 거부를 모델에게 알리기** (N11=예) 시스템 프롬프트가 아니라 앱이 보내는 user 메시지다. 멈춘 응답 뒤의 user 메시지에, 실행되지 않은 도구 호출마다 오류 `tool_result` 블록을 먼저 두고 이 문구를 둔다. 멈춘 응답을 하나도 남기지 않았으면 마지막 user 메시지 끝에 텍스트 블록으로 붙인다. 요청의 다른 부분을 끝내지 않을 가능성이 커지고, 거부된 요청이 남아 있는 한 다시 거부될 수 있다고 알린다.
```
위 응답은 안전 분류기가 멈췄다. 도구나 API 오류가 아니다. 나머지는 보류됐고, 그 안에서 끝나지 않은 도구 호출은 실행되지 않았다. 그 내용을 표현을 바꿔서라도 다시 만들지 않는다. 멈춘 것이 옳았다고 가정한다. 자동 안전 검사가 응답을 멈췄다고 사람에게 말하고, 왜 그랬는지 추측하지 않는다.
```
원문:
```text
Your response above was stopped by a safety classifier — this is not a tool or API error. The rest of it was withheld, and tool calls in it that had not finished did not run. Do not produce that content again, even reworded. Assume the stop was right. Tell the person that an automated safety check stopped the response and don't guess why it happened.
```

## 제거 검토

초안에 있으면 제거할지 묻는다. [opus-5-5.md](opus-5-5.md)의 제거 검토도 함께 적용한다.
- 짧게 쓰려고 문법을 생략하라는 규칙(조사·주어 생략, 개조식 강요 등). 이전 모델용 문체 규칙으로, 없애면 글이 더 자연스럽고 읽기 쉬워진다.
- 응답 본문에 추론 과정을 쓰라는 지시. `reasoning_extraction` 거부 대상이다. 추론을 보려면 `display: "summarized"`를 쓴다.
- 대화 도중에 시스템 프롬프트나 도구 목록을 바꾸는 구성. 400 오류가 난다. 새 대화에서 바꾸거나 새 메시지로 넣는다.
- structured outputs·strict 도구 스키마의 `nullable` 같은 비표준 키워드. `anyOf`에 `{"type": "null"}`을 넣는 방식으로 바꾼다.

## 실행 설정 권고

- `output_config.effort`: 기본값 `medium`에서 시작해 명시적으로 설정한다. Opus 5.5의 값을 그대로 가져오지 말고 `low`를 포함해 몇 단계를 자기 작업으로 비교한다(품질, 토큰, 작업당 비용).
- `max_tokens`: 사고도 포함된다. 에이전트 코딩은 128,000으로 두고 스트리밍한다.
- `thinking`: 설정하지 않는다(항상 켜짐). `disabled`와 `budget_tokens`는 400 오류다. Q2를 넣었으면 `display: "updates"`(베타 헤더 `thinking-display-updates-2026-08-18`)로 진행 보고를 보이게 하고, `text` 블록과 텍스트가 있는 `thinking` 블록을 보여 준다. `display: "summarized"` 요약은 사고가 끝난 뒤에 오므로, 스트리밍하면 그동안 진행 표시를 따로 하고 유휴 타임아웃은 어떤 이벤트든 받으면 초기화한다. 사고 중에는 약 1초마다 빈 `thinking_delta`가 온다.
- 대화 기록은 추가만 한다. 시스템 프롬프트와 도구 목록은 세션 첫 요청에서 확정하고, MCP 서버의 도구 목록이 바뀔 수 있으면 고정한다. 빈 사고 블록도 빼지 않고 돌려보낸다.
- 긴 명령(N4): 명령이 5분을 넘기면 프롬프트 캐시를 1시간 유지로 쓴다. 공식 테스트에서 긴 명령이 있는 작업 비용이 20~25% 줄었다. 1시간 캐시 쓰기는 더 비싸므로 작업 특성에 맞게 고른다.
- 압축(베타)을 쓰면 요약을 담을 `max_tokens`를 16,000 이상, `xhigh`·`max`에서는 64,000 이상으로 두고 스트리밍한다. 요청 시 압축이면 요약을 요청하는 호출에, 토큰 임계값 압축이면 압축을 켜는 모든 호출에 설정한다.
- structured outputs·strict 도구: `stop_reason`을 먼저 확인한다. JSON은 `end_turn`일 때만, 도구 호출은 `tool_use`일 때만 쓴다. `schema_enforcement_failed`면 출력을 버리고 정해진 횟수까지만 재시도한다. 원문에 없을 수 있는 값은 스키마에서 `null`을 허용한다.
- 데이터 보존: 무데이터 보존(ZDR) 대상이 아니면 30일 데이터 보존이 필요하다. 아니면 400 오류다.
- fast mode: Opus 5.6 요청에 fast mode를 쓸 수 없으면 `speed: "fast"`가 오류를 낸다. 옮기기 전에 사용 가능 여부를 확인한다.
- MCP 커넥터: 서버 이름에 콜론 같은 문자가 있으면(예: `localhost:8080`) 400 오류가 날 수 있다. ASCII 영문자, 숫자, 하이픈, 밑줄로 된 짧은 이름을 쓴다.
- 배치: `output-300k-2026-03-24` 베타 헤더가 효과가 없다. 배치 출력은 표준 한도 안에 둔다.
- 컴퓨터 사용: Amazon Bedrock에서 `computer_20251124` 도구는 400 오류다. `computer_toolset_20260801` 툴셋으로 옮긴다.
- 모델 전환: Opus 5.6의 사고 블록은 다른 모델로 넘어가지 않고, 만든 계정(또는 연결된 계정)에서만 쓰인다. 라우터나 폴백이 다른 모델로 옮겨도 전체 기록을 계속 보내고, 대화는 시작한 계정에서 이어 간다.
- 도구 호출: 서버 도구와 클라이언트 도구를 한 응답에서 함께 부르는 일이 Opus 5.5보다 잦다. 둘 다 쓰면 도구 루프가 이를 처리하는지 확인한다.
- 대화 중간 시스템 메시지가 도구 결과 뒤에 오면 무시될 수 있다. 시스템 메시지 첫 줄에 소개 문장을 둔다.
- 거부 대응: `stop_details.category`로 분류를 확인한다. 서버 측 폴백(베타)은 Opus 5.5, Opus 5, Opus 4.8로 재시도할 수 있고, `general_harms`와 `reasoning_extraction`은 재시도하지 않는다.
- Opus 5.5에서 옮기는 통합이면 변경 사항 문서의 호환성을 깨는 변경을 확인하라고 안내한다(https://platform.claude.com/docs/en/models/opus-5-6/whats-new-opus-5-6).

## 검수 항목

- [ ] 이 문서의 스니펫은 사용자가 해당 동작을 확인하거나 예상한다고 답한 것만 들어갔다
- [ ] Q1은 코딩 작업에 들어가지 않았고, 시스템 프롬프트 맨 앞에 있다
- [ ] Q3을 넣었어도 G4의 확인 목록이 규칙으로 남아 있다
- [ ] Q4는 하네스 시스템 메시지로 권고했다 (프롬프트에 넣었다면 효과가 작다고 알렸다)
- [ ] 문법을 생략하는 문체 규칙과 응답에 추론을 쓰게 하는 지시가 없다
- [ ] 사고를 끄는 설정, `budget_tokens`, 대화 중 시스템 프롬프트·도구 변경에 의존하지 않는다
- [ ] effort와 max_tokens 권고가 명시되어 있다
