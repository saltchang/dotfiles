# Tasks

## 1. 偵測 zmx session 中的 agent

- [x] 1.1 撰寫測試：attach zmx session 的 window 顯示 session 中的 Claude 與 Codex，session 中只有 shell 時不顯示，detach 後不再顯示，兩個 window 同時 attach 時都顯示，`Alt+a` 清單列出並跳到該 window
- [x] 1.2 在 `agent_status.py` 從 zmx client 的 cmdline 取 session 名稱，以 `zmx list` 與 `ps` 取得 session 的前景程序，交給 `window_status` 判斷 agent

## 2. zmx 中的 hook 事件

- [ ] 2.1 撰寫測試：zmx 中的 hook 事件更新 attach 的 window，包括換 window attach、session 在 kitty 外建立，以及 detach 後原 window 直接執行的 agent 不受影響
- [ ] 2.2 在 `hook_main` 遇到 `ZMX_SESSION` 時，於檔案鎖下把 `transition` 的結果寫入以 session 命名的狀態檔
- [ ] 2.3 在 `window_status` 對 zmx window 套用狀態檔中較新的狀態

## 3. 文件

- [ ] 3.1 更新 README 的限制與排錯，列出 zmx 的支援範圍
