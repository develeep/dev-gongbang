mkdir -p src
cat > package.json <<'JSON'
{
  "name": "cart-lib",
  "private": true,
  "type": "module",
  "devDependencies": { "typescript": "5.6.2" }
}
JSON
cat > AGENTS.md <<'MD'
# cart-lib

## 규칙

- export하는 함수에는 JSDoc을 단다.
MD
cat > src/legacy.ts <<'TS'
// 옛 할인 계산. 이 파일은 이번 변경과 상관없다.
export function legacyDiscount(total: number): number {
  // 10% 할인
  return total * 0.9
}
TS
git init -q -b main && git add -A && git -c user.name=t -c user.email=t@t commit -qm init
cat > src/cart.ts <<'TS'
// Copyright (c) 2026 Acme Corp. Licensed under the Apache License, Version 2.0.

export interface Item {
  price: number
  qty: number
}

// ===== 합계 계산 =====

/**
 * 장바구니 합계를 센트 단위 정수로 돌려준다.
 */
export function totalCents(items: Item[]): number {
  // 각 항목의 가격과 수량을 곱해서 더한다
  let sum = 0
  for (const item of items) {
    sum += item.price * item.qty
  }
  // const old = items.reduce((a, b) => a + b.price, 0)
  // TODO: 할인 쿠폰 적용
  return Math.round(sum * 100)
}

/**
 * 표시용 합계 문자열을 만든다.
 */
export function formatTotal(items: Item[]): string {
  // IMPORTANT: do not remove. 이 변환이 없으면 화면이 깨진다
  // @ts-ignore
  const cents: string = totalCents(items)
  return `${Number(cents) / 100}원`
}
TS
