# GPT-6.3 Astra 가이드

출처: https://developers.openai.com/api/docs/guides/latest-model ("Using GPT-6.3")
모델·파라미터 출처:
- https://developers.openai.com/api/docs/models/gpt-6.3-astra
- https://developers.openai.com/api/docs/models
- https://developers.openai.com/api/docs/guides/reasoning
- https://developers.openai.com/api/docs/guides/persistent-reasoning
확인일: 2026-12-16 (출처 문서와 대조)

GPT-6.3 문서는 기존 프롬프트에서 시작해 넓은 지시를 하나씩 빼 보라고 하고, 조정이 필요한 동작에 쓸 문구 다섯 개만 준다. 그래서 이 파일은 GPT-6.3에서 달라진 것만 두고, 조립 골격, 결정 질문, 프롬프트 반영 스니펫은 [gpt-6-2.md](gpt-6-2.md)를 함께 읽어 쓴다. 스니펫 아래 "원문"은 공식 문서의 영어 문장 그대로다. B2=영어이면 원문을 바탕으로 쓰고, 그 외 언어이면 한국어 스니펫을 바탕으로 쓴다.

## 목차
- 특성 요약
- 결정 질문
- 프롬프트 반영
- 제거 검토
- 실행 설정 권고
- 검수 항목

## 특성 요약

- 모델 ID는 `gpt-6.3-astra`이다. OpenAI는 코딩, 시각 디자인, 전문 업무용 주력 모델로 소개한다. GPT-6.3에는 Sol과 Luna가 없다. 모델 목록은 지능과 비용의 균형에는 GPT-6.2 Sol(`gpt-6.2-sol`)을, 대량·단순 작업에는 GPT-6 Luna(`gpt-6-luna`)를 권한다. B1에서 GPT-6.3 Astra를 고른 사용자가 비용에 민감한 작업을 설명하면 한 줄로 알린다.
- 가격(100만 토큰당 입력/캐시된 입력/출력): $8/$0.40/$40. 입력이 272K 토큰을 넘는 요청은 요청 전체에 $16/$0.80/$60이 적용된다. Batch는 절반, Fast mode는 2배다.
- 컨텍스트 1.05M 토큰, 최대 입력 922K 토큰, 최대 출력 128K 토큰, 지식 컷오프 2026-05-18 (모델 페이지 기준).
- 입력은 텍스트, 이미지, 오디오다. 오디오는 Responses API에 그대로 보내므로 먼저 텍스트로 옮겨 적을 필요가 없다. 영상은 `video_read` 도구로 읽는다.
- reasoning effort는 `low`, `medium`, `high`, `xhigh`, `max`를 받는다. 기본값은 문서에 적혀 있지 않다.
- persistent reasoning(beta, Responses API)이 새로 생겼다. effort를 정하는 대신 기한을 주면, 모델이 여러 번 시도하고 검증하며 최대 24시간까지 한 작업을 이어 간다. effort와 함께 쓸 수 없다.
- Pro mode와 Ultrafast mode를 지원하지 않는다. Fast mode는 지원한다.
- Chat Completions, Responses, Batch를 지원한다. 문서는 GPT-6.2 Astra에서 옮길 때 다른 API 설정, 도구, reasoning effort를 대부분 그대로 둘 수 있다고 한다. 그래서 [gpt-6-2.md](gpt-6-2.md)의 API 제약(샘플링 파라미터 제거, 도구 호출은 Responses, 앞부분 유지)을 그대로 따른다. GPT-6.3 문서가 이 제약을 하나씩 다시 확인해 주지는 않는다.
- GPT-6.3 문서에는 동작 관찰이 없다. [gpt-6-2.md](gpt-6-2.md) "특성 요약"의 동작 관찰(간결한 기본 문체, 장애물 누락 비율 등)은 GPT-6.2에서 잰 것이므로 GPT-6.3에서는 평가로 확인한다.

## 결정 질문

[gpt-6-2.md](gpt-6-2.md)의 M1~M8을 같은 조건으로 쓰고, 아래를 더한다.

| ID | 조건 | 질문 | 종류 |
|---|---|---|---|
| M9 | A2=멀티턴 또는 에이전트 | 사용자가 결과에 반박하면 근거를 따져 보고, 맞으면 고치고 아니면 이유를 들어 유지하게 할까요? | 전체 |
| M10 | M4=예 | 진행 보고 주기를 정할까요? (약 60초마다 / 큰 단계가 바뀔 때만) | 에이전트 |
| M11 | 코드로 2D·3D 애니메이션을 만드는 작업 | 움직임이 어떻게 보여야 하는지 알려 주세요. 쓸 기술이 정해져 있나요? | 전체 |
| M12 | API·에이전트 + 감독 없이 오래 걸리는 작업 | 모델이 스스로 진척을 확인할 수 있는 작업이고, 몇 시간씩 걸려도 되나요? (예 → persistent reasoning / 아니오 → effort 지정) | API·에이전트 |

M12는 프롬프트 문구가 아니라 실행 설정 권고로 반영한다.

## 프롬프트 반영

[gpt-6-2.md](gpt-6-2.md)의 P1~P7을 같은 조건으로 쓰고, 아래를 더한다. P8~P12의 원문은 OpenAI가 Codex 시스템 프롬프트에서 발췌한 것이다.

**P8. 반박 판단** (M9=예)
```
사용자가 작업 결과에 반박하면 그 의견을 근거로 평가한다. 내 추론이 여전히 맞으면 이유를 들어 유지한다. 확신이 없으면 더 조사한다. 틀렸으면 무엇이 틀렸는지 구체적으로 인정하고 고친다.
```
원문:
```text
When the user challenges your work, evaluate the feedback on its merits. If your reasoning still holds, defend it. If you're unsure, investigate further. If you were wrong, acknowledge the specific mistake and correct it.
```

**P9. 막히면 방식 바꾸기** (M1=진행) P1이나 P2 뒤에 넣는다. 문서는 감독 없이 도는 작업에 세 가지를 함께 권한다. 결과를 검증하는 방법을 정해 준다(C14). 요청한 것과 다른 결과로 대신하기 전에는 사용자에게 확인하게 한다. 장애물이 작업 일부만 막으면 나머지를 끝내고 못 한 부분과 이유를 설명하게 한다(P7이 이 내용이다).
```
고른 방식 때문에 장애물이 생겨 작업을 멈추거나 미루게 되면, 작업 범위 안에서 방식을 바꿔 계속한다. 사용자의 지시, 적용되는 정책, 실제 기술적 의존성이 그와 별개로 멈춤을 요구할 때만 예외다.
```
원문:
```text
If your chosen approach creates an obstacle causing you to stop or pause work, change your approach within the task scope and continue unless the user's instructions, an applicable policy, or a genuine technical dependency independently requires that condition.
```

**P10. 진행 보고 주기** (M10=약 60초마다) [gpt-6-2.md](gpt-6-2.md) P4 첫 문단의 "큰 단계가 바뀔 때만" 문장 대신 넣는다. 둘을 함께 넣으면 주기가 충돌한다. 앱이 한 줄 상태만 보여 주면, 무엇을 보고할지(계획, 주요 발견, 방향 전환)도 함께 적는다. 바뀐 것이 없으면 일상적인 보고는 건너뛰어도 된다고 문서가 밝힌다.
```
작업이 이어지는 동안 약 60초마다 짧은 진행 보고를 보낸다. 하던 단계가 끝난 자연스러운 시점에 보내고, 그다음 작업을 계속한다.
```
원문:
```text
During ongoing work, aim to send a brief commentary update roughly every 60 seconds. Send the update at a natural time after the step you are working on. Then carry on with the task.
```

**P11. 외부 독자용 글** (M3에서 외부 독자에게 보낼 글을 쓴다고 답함) [gpt-6-2.md](gpt-6-2.md) P3 둘째 문단 뒤에 넣는다. 내부 메모를 메시지로 바꾸는 앱이면 요청마다 독자와 목적을 함께 주라고 문서가 권한다.
```
글을 쓰는 데 도움이 되는 맥락과 그 글에 들어갈 정보를 구분한다. 관련 없는 배경, 내부 검토 과정, 사용자가 이 독자와 나눌 뜻이 없을 법한 정보는 뺀다.
```
원문:
```text
Distinguish between context that helps you write and information that belongs in the communication. Leave out irrelevant background, internal deliberations, and information the user would not reasonably intend to share with this audience.
```

**P12. 코드 애니메이션** (M11) M11에서 받은 움직임 설명은 이 스니펫 앞에 적는다. 쓸 기술이 정해져 있지 않으면 WebGL과 Blender가 예시이지 요구가 아니라고 적는다. 모델이 렌더링한 장면을 볼 수 있으면 프레임 사이의 움직임을 확인하게 한다(예: 다음 걸음까지 발이 땅에 붙어 있는지).
```
WebGL, Blender 같은 소프트웨어로 코드 기반 2D·3D 애니메이션을 만들 때는 사실적인 물리, 정확한 해부 구조, 구도가 잡힌 장면을 갖춘다. 이미지 생성으로 만든 그림을 평면으로 휘거나 변형해 움직이는 방식은 피한다.
```
원문:
```text
For code-driven 2D and 3D animations in WebGL, Blender, and similar software, high quality generations combine realistic physics, accurate anatomy, and compositional scenes, avoiding flat 2D warping or morphing of ImageGen-generated images.
```

## 제거 검토

[gpt-6-2.md](gpt-6-2.md)의 목록을 그대로 쓰고, 다음을 더한다.

- `reasoning.mode: "pro"`. GPT-6.3 Astra는 Pro mode를 지원하지 않으므로 `mode`를 뺀다.
- `service_tier: "ultrafast"`. `"fast"`로 바꾸거나 생략한다. Agents API에서는 모델을 바꾸는 요청에서 tier도 함께 바꾼다. 생략하면 `"ultrafast"`가 남아 갱신이 실패한다.
- 형식, 코딩 스타일, 프런트엔드 디자인에 관한 넓은 지시. 문서는 하나씩 빼며 운영에서 쓰는 reasoning 설정으로 같은 작업을 비교하라고 한다. [gpt-6-2.md](gpt-6-2.md)의 P5·P6도 여기에 든다. 앱이 기대는 관례, 디자인 요구, 출력 형식은 남긴다.
- "항상 요약과 다음 단계를 붙인다" 같은 고정 출력 지시. 앱이 한 줄 상태만 필요하면 뺀다.
- 오디오를 텍스트로 옮겨 적은 뒤 넘기는 전처리. 말투나 배경음이 필요한 작업이면 오디오를 그대로 보낸다.

## 실행 설정 권고

[gpt-6-2.md](gpt-6-2.md)의 실행 설정 권고를 쓰되, 다음이 다르다.

- `reasoning.effort`: `low`~`max`. 기본값이 문서에 없으므로 값을 명시한다. GPT-6.2 Astra에서 옮기면 기존 값을 그대로 두고 시작한다. reasoning 문서는 `high`를 복잡한 워크플로와 에이전트 작업에, `xhigh`를 평가에서 분명한 이득이 확인될 때만 권한다.
- persistent reasoning(M12=예): `reasoning.experimental.persistent.deadline`을 `"24h"`로 둔다. 받는 값은 이것 하나다. `tools`에 `{"type": "clock"}`을 넣고 `reasoning.effort`는 넣지 않는다. `background: true`로 돌리고 결과를 나중에 조회한다.
  - 맞는 작업: 디자인 다듬기, 일정 충돌 해결, 제약마다 해답을 시험하기처럼 모델이 스스로 진척을 평가할 수 있는 작업.
  - 비용: 토큰 사용량이 늘 수 있다. 문서는 규모를 키우기 전에 effort 지정과 품질·토큰을 비교하라고 한다.
  - 기한: 대기열에서 기다린 시간과 도구 결과를 기다린 시간도 기한에 들어간다. 기한이 지나면 `status: "incomplete"`, 이유 `reasoning_deadline_exceeded`로 끝난다.
  - 이어 가기: 요청마다 처음의 `reasoning` 설정과 `clock`을 포함한 `tools`를 다시 보낸다.
  - 쓸 수 없는 곳: Conversations API, Responses의 `truncation` 파라미터, Responses의 multi-agent.
  - beta이므로 API가 바뀔 수 있다고 "다음 단계"에 적는다.
- `service_tier`: `"ultrafast"`를 쓰지 않는다. 속도가 필요하면 `"fast"`(Standard의 2배 가격)를 쓴다.
- 캐싱: 30분 캐시 쓰기는 100만 토큰당 $10, 12시간은 $20이다. 272K를 넘는 요청은 각각 $20, $40이다.
- 영상: `tools`에 `video_read`를 넣는다. 오디오는 입력으로 그대로 보낸다.

```yaml
model: gpt-6.3-astra
reasoning:
  effort: <low|medium|high|xhigh|max>   # 근거. persistent reasoning이면 이 줄을 뺀다
  # experimental: {persistent: {deadline: "24h"}}   # M12=예. tools에 clock 추가
text:
  verbosity: <low|medium|high>           # 근거
max_output_tokens: <값>                  # reasoning 포함
```

## 검수 항목

- [ ] [gpt-6-2.md](gpt-6-2.md)의 검수 항목을 통과했다
- [ ] `reasoning.mode: "pro"`와 `service_tier: "ultrafast"`가 없다
- [ ] persistent reasoning을 권고했다면 `reasoning.effort`가 없고, `clock` 도구와 beta 안내가 있다
- [ ] P10을 넣었다면 P4의 "큰 단계가 바뀔 때만" 문장이 함께 들어 있지 않다
- [ ] P5·P6이나 넓은 형식 지시를 넣었다면 하나씩 빼며 평가하라는 안내가 "다음 단계"에 있다
- [ ] GPT-6.2 가이드의 동작 관찰에 기댄 스니펫(P7 등)을 넣었다면 GPT-6.3에서 평가하라는 안내가 "다음 단계"에 있다
