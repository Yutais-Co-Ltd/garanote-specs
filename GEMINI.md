\# moto\_helper 開發規範

\- 技術棧：Flutter (Dart) + sqflite + material\_ui，介面一律使用台灣繁體中文。

\- 嚴禁執行任何終端機指令（包含 flutter run、flutter pub get、flutter build），所有編譯與測試由我手動執行。

\- 修改程式碼時，只能讀取並修改我用 @ 明確指定的檔案，禁止自行搜尋或掃描其他目錄。

\- 單一 Dart 檔案盡量控制在 300 行以內，過長時主動拆分為獨立 Widget 檔案。

