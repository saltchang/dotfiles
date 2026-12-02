# Design

## Context

- kitty 每 0.2 秒對每個 window 執行 `window_status`：以 `window.child.foreground_processes` 的 cmdline 判斷 agent，讀畫面文字推斷狀態，結果存在 window 的 user var `dotfiles_agent_state`。狀態列、點擊跳轉與 `Alt+a` 清單都讀這個 user var。
- hook 事件以 agent 環境中的 `KITTY_PID`、`KITTY_WINDOW_ID` 送到 window，在 kitty 內由 `transition` 算出新狀態。
- zmx session 中的程序由 zmx daemon 啟動，環境帶有 `ZMX_SESSION=<名稱>`，以及建立 session 時（若在 kitty 中）的 kitty 變數。attach 的 window 前景程序是 `zmx attach <名稱>` client。
- `zmx list` 每行列出 `name=<名稱>` 與 `pid=<session 內第一個程序>`。
- 畫面文字本來就是 window 自己的畫面，zmx client 會把 session 畫面畫在其中，因此畫面推斷不需改動。

## Goals / Non-Goals

**Goals:**

- 在 kitty 內，把 attach 中 zmx session 的前景程序當作該 window 的前景程序來判斷 agent。
- hook 事件不依賴建立 session 的 kitty window，改以 zmx session 名稱傳遞。

**Non-Goals:**

- 不改狀態列、`Alt+a` 清單與跳轉的程式；它們讀 window 的 user var，zmx window 有了 user var 後自然支援。

## Decisions

1. **以 `zmx list` 加 `ps` 找 session 內的前景程序。** window 前景是 zmx client 時，從 cmdline 取 session 名稱，用 `zmx list` 查到 session 的程序 pid，再以 `ps -o tpgid=` 取該 tty 的前景 process group，用 kitty 的 `processes_in_group` 與 `cmdline_of_pid` 取得 cmdline，交給既有的 `describe`。`zmx list` 與 `ps` 的結果快取 1 秒，與 kitty 自身的程序快取相同。考慮過讀 `/proc/*/environ` 找 `ZMX_SESSION`，但 macOS 沒有 `/proc`，且掃描全部程序的環境成本更高。
2. **zmx 中的 hook 由 hook 程序自己算狀態，寫入以 session 命名的檔案。** agent 環境有 `ZMX_SESSION` 時，hook 不送事件給 kitty window，而是在檔案鎖下讀取 `<runtime dir>/kitty-agent-status-<uid>/zmx-<名稱>.json`，套用 `transition` 後寫回，並遞增計數 `zmx_seq`。kitty 端偵測到 zmx window 的 agent 時，若檔案的 `zmx_seq` 與 window 上次套用的不同，就以檔案狀態取代 window 的狀態，再照常以畫面修正。如此不需要 kitty 的位置，session 在 kitty 外建立、換 window 或同時 attach 多個 window 都適用。考慮過由 hook 對所有 window 送 `kitty @ set-user-vars` 再由 window 自行過濾，但在 kitty 外建立的 session 沒有 `KITTY_LISTEN_ON`，送不到。
3. **有 `ZMX_SESSION` 時一律走檔案。** 即使 agent 環境帶有建立時 window 的 `KITTY_WINDOW_ID`，也不送事件到該 window，避免 detach 後干擾原 window 中直接執行的 agent。也因此不要求 `KITTY_AGENT_STATUS=1`，因為在 kitty 外建立的 session 沒有這個變數。

## Risks / Trade-offs

- [hook 與 kitty 算出的 runtime dir 不同，例如 kitty 與 zmx 的 `XDG_RUNTIME_DIR` 不一致] → 兩端都用 `XDG_RUNTIME_DIR`，沒有時用系統暫存目錄；不一致時只會退回畫面推斷，不會顯示錯的 window。
- [zmx 的 hook 狀態以上一個 hook 狀態為基礎計算，不含畫面推斷的結果] → `transition` 的判斷主要依賴 hook 序列，差異只影響少數邊界情況。
- [session 結束後狀態檔留在 runtime dir] → 檔案很小；同名 session 重新建立時，新 agent 的 `SessionStart` 會覆蓋舊狀態。
- [`zmx list` 每秒執行一次] → 只在有 window 前景是 zmx client 時執行。
