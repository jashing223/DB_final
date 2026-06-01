# report3 包含這次作業要求的進度
## 根據老師建議的修改
- Appointment 刪除 Doc_License, 僅保留 Doc_Staff_ID
## 和 root 的 trigger.DDL 差異
- 移除 record_lock 檢查
- 移除 treatment detail 更新時重新抓 current price 邏輯 (trigger 2)
- 移除 庫存管理 (trigger 5) 
## 折衷方案
- Pet table 改使用 PetBase，未來操作**以 Pet(view) 來操作**
- - 因為 Age 計算的關係
- - p.s. 包含 CURDATE() 會讓它沒辦法直接寫在 create table 裡面
- Invoice 配合 trigger 算 total price 
- - total bill 沒辦法直接用 sum (Historical_Price * Numeric_Value) 寫死在 DDL
## 附註
- `/report3/ALL_in_One.DDL` 包含所有以下檔案的內容集合:
- - `/report3/database.DDL`
- - `/report3/trigger.DDL`
- - `/report3/view.DDL`
如果放在同檔案繳交比較方便，可以直接拿 `ALL_in_One.DDL` 來用
---
## additional constraints
- 預設如果給住院、不給住 0 天
- 定價不得爲負數
## trigger (intermediate)
- record_locked 有 lock 要給就噴錯
- invoice 以及 庫存 的計算中間層
(資料庫資訊最大，藥品價格登記交給資料庫：e.g. 前端預期不能自己輸入 historic price)
- insert, update catalog 是直接抓最新價格，不給輸入價格
- insert, update, delete treatment detail -> invoice 會自己重算金額 (total bill)
- 在 lock 觸發時，會自動減庫存
- 有 lock 不給修改 medical record