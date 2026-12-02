# Proposal

## Why

kitty agent 狀態列以 window 的 foreground process 與 agent hook 帶來的 kitty 環境變數判斷 agent。agent 在 zmx session 裡執行時，window 的 foreground process 是 zmx client 而不是 agent，hook 拿到的 kitty window 也可能是建立 session 的那個 window，而不是目前 attach 的 window，因此狀態列不顯示這些 agent，`Alt+a` 清單也不列出它們。

## What Changes

- 本機 kitty window 中 attach 的 zmx session 裡執行 Claude 或 Codex 時，狀態列顯示該 agent 與其狀態，與直接在 kitty 執行時相同。
- agent 狀態改變時，狀態列隨之更新。
- 點擊狀態列中的該 agent，或在 `Alt+a` 清單選取它，會跳到 attach 該 zmx session 的 window。
- zmx session 從 window detach 後，該 window 不再顯示這個 agent。
- 同一個 zmx session 同時 attach 到多個 window 時，每個 attach 中的 window 都顯示該 agent。
- README 的限制說明改為列出 zmx 的支援範圍。

## Non-goals

- 沒有 attach 到任何 kitty window 的 zmx session。
- 經 SSH attach 遠端機器上的 zmx session。
- tmux 等其他 multiplexer。

## Decisions

使用者的決定：

1. 只支援 zmx 與 kitty 在同一台機器上；經 SSH attach 的遠端 zmx 不支援。理由：遠端需要另一套跨機器回報狀態的機制，範圍與工作量明顯變大。
2. 同一個 zmx session 先後或同時 attach 到多個 kitty window 時，狀態跟著 attach 走：目前 attach 的每個 window 都顯示該 agent，已 detach 的 window 不再顯示。

AI 自行做的決定：

1. zmx session 裡的 agent 結束後，attach 中的 window 顯示與直接執行時相同的結束行為。
2. zmx session 裡沒有執行 agent（例如只有 shell）時，attach 的 window 照一般 shell 處理，不顯示 agent。
3. 本次不涉及新畫面，沒有 prototype；狀態列與 `Alt+a` 清單沿用現有樣式。

## Capabilities

### New Capabilities

- `kitty-agent-status`: kitty 狀態列與 `Alt+a` 清單偵測、顯示 coding agent 狀態並跳到其 window，包含在 zmx session 中執行的 agent。

### Modified Capabilities

無。

## Impact

- `.config/kitty/agent-status/agent_status.py`：agent 偵測與 hook 事件對應 window 的方式。
- `.config/kitty/agent-status/agent_picker.py`：`Alt+a` 清單的 agent 偵測。
- `.config/kitty/agent-status/README.md`：限制與排錯說明。
- 執行時依賴本機的 `zmx` 指令；沒有安裝 zmx 時行為不變。
