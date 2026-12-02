# kitty-agent-status Specification

## Purpose

在 kitty 狀態列與 `Alt+a` 清單顯示每個 kitty window 中 coding agent（Claude、Codex）的狀態，並能跳到該 window；涵蓋直接執行與在本機 zmx session 中執行的 agent。

## Requirements

### Requirement: 顯示 zmx session 中的 agent

當本機 kitty window attach 的 zmx session 中正在執行 Claude 或 Codex 時，系統 SHALL 在狀態列與 `Alt+a` 清單把該 agent 顯示在這個 window，狀態與直接在 kitty 執行時一致，包括 agent hook 回報的狀態與其後的變化。

#### Scenario: zmx 中的 Claude 顯示在 attach 的 window

- **GIVEN** kitty window A attach 了 zmx session S
- **WHEN** S 中的 Claude 正在執行任務
- **THEN** 狀態列在 window A 的位置顯示 Claude 的 Working 狀態

#### Scenario: zmx 中的 Codex 出現在 Alt+a 清單

- **GIVEN** kitty window A attach 了 zmx session S，S 中執行 Codex
- **WHEN** 使用者按 `Alt+a`
- **THEN** 清單列出 window A 的 Codex 與其狀態

#### Scenario: zmx session 中沒有 agent

- **GIVEN** kitty window A attach 了 zmx session S，S 中只有 shell
- **WHEN** 狀態列更新
- **THEN** window A 不顯示任何 agent

#### Scenario: agent 需要回應

- **GIVEN** kitty window A attach 了 zmx session S，S 中的 Claude 正在執行任務
- **WHEN** Claude 要求批准一個工具呼叫
- **THEN** 狀態列在 window A 的位置顯示 Action Required

#### Scenario: 換 window attach 後收到 hook 事件

- **GIVEN** zmx session S 在 window A 建立，之後從 A detach，再 attach 到 window B
- **WHEN** S 中的 agent 完成本輪回覆
- **THEN** 狀態列在 window B 的位置顯示 Turn completed

#### Scenario: session 不是在 attach 的 window 中建立

- **GIVEN** zmx session S 在 kitty 之外建立，例如在背景或另一個 terminal，之後 attach 到 window A
- **WHEN** S 中的 Claude 要求批准一個工具呼叫
- **THEN** 狀態列在 window A 的位置顯示 Action Required

### Requirement: 跳到 attach zmx session 的 window

當使用者點擊狀態列中 zmx session 裡的 agent，或在 `Alt+a` 清單選取它時，系統 SHALL 跳到 attach 該 session 的 window。

#### Scenario: 點擊狀態列

- **GIVEN** window A attach 了 zmx session S，S 中執行 Claude，目前焦點在別的 tab
- **WHEN** 使用者點擊狀態列中 window A 的 Claude
- **THEN** kitty 切到 window A

#### Scenario: 從 Alt+a 清單選取

- **GIVEN** window A attach 了 zmx session S，S 中執行 Codex
- **WHEN** 使用者在 `Alt+a` 清單選取這個 Codex 並按 Enter
- **THEN** kitty 切到 window A

### Requirement: 狀態跟著 zmx attach 走

系統 SHALL 只在目前 attach zmx session 的 window 顯示該 session 中的 agent；同時 attach 多個 window 時，每個 window 都顯示。

#### Scenario: detach 後不再顯示

- **GIVEN** window A attach 了 zmx session S，S 中執行 Claude
- **WHEN** 使用者從 window A detach S
- **THEN** 狀態列不再在 window A 的位置顯示這個 Claude

#### Scenario: 同時 attach 到兩個 window

- **GIVEN** zmx session S 中執行 Claude
- **WHEN** window A 與 window B 同時 attach S
- **THEN** 狀態列在 window A 與 window B 的位置都顯示這個 Claude 與相同狀態

### Requirement: 不在 zmx 中的 agent 行為不變

當 agent 不在 zmx session 中執行時，系統 SHALL 維持既有的偵測、狀態與跳轉行為。

#### Scenario: detach 後在原 window 直接執行 agent

- **GIVEN** zmx session S 在 window A 建立並執行 Claude，之後從 A detach，A 改為直接執行另一個 Claude
- **WHEN** S 中的 Claude 狀態改變
- **THEN** window A 顯示的仍是直接執行的 Claude 的狀態，不受 S 影響
