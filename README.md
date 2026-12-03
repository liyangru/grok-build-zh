# Grok Build 简体中文

给 Grok Build（Cursor）补上官方语言包盖不到的界面文字。官方「Chinese (Simplified) Language Pack」继续负责「文件 / 编辑 / 查看 / 帮助」这些 VS Code 自带菜单。这份补丁只翻译 Grok Build 自己的主页、智能体、设置和提问卡片。

## 安装

1. 先在扩展里安装并启用 **Chinese (Simplified) Language Pack**。
2. 完全退出 Grok Build。
3. 在本目录执行：

```powershell
powershell -ExecutionPolicy Bypass -File .\apply.ps1 -CursorRoot D:\cursor
```

`CursorRoot` 是安装目录，里面要有 `Cursor.exe`。

4. 重新打开 Grok Build。

## 恢复

```powershell
powershell -ExecutionPolicy Bypass -File .\apply.ps1 -CursorRoot D:\cursor -Restore
```

恢复会用安装时留下的 `.zh-bak` 把界面页和校验改回去，并停用补丁脚本。

## 它怎么工作

启动页在 `workbench.js` 之前加载 `Cursor_Localization.js`。脚本只替换对得上的界面短句：

- 不整页反复扫描
- 不改样式，不删除 React 节点
- 对话正文、代码、仓库名、分支名、模型名保持原文

改过启动页之后，必须按文件内容更新 `product.json` 里对应的校验。`apply.ps1` 会做这件事。

## 注意

补丁跟 Grok Build 的界面文案绑在一起。软件更新后如果句子改了，需要重新对照并再执行一次安装脚本。
