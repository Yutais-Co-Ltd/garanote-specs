# moto_helper 專案規則

1. **UI 語言**：所有使用者可見的 UI 文字一律使用繁體中文。
2. **資料庫**：資料儲存採本地 SQLite（使用 `sqflite`），不使用雲端資料庫。
3. **品質檢查**：每次修改程式碼後，必須執行 `flutter analyze` 並確認沒有任何錯誤，才算完成。

## 資料夾分層（lib/）

- `models/`：資料模型
- `database/`：SQLite 資料庫存取
- `screens/`：頁面
- `widgets/`：可重用元件
- `services/`：商業邏輯與服務
