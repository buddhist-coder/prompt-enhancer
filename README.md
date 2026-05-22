# prompt-enhancer

> 跨 Claude Code 和 Codex CLI 的提示词增强 skill。
> 输入一段简短的编程类提示词，按 7 个维度补全为高质量、可直接执行的版本。

## 是什么

`prompt-enhancer` 是一个 [Agent Skill](https://developers.openai.com/codex/skills)，
同时支持 [Claude Code](https://claude.com/claude-code) 和 [OpenAI Codex CLI](https://developers.openai.com/codex/cli)。

调用时，它会：

1. 识别你的原始需求属于 8 类编程任务中的哪一类（implement / fix / investigate / refactor / document / review / test-writing / performance）；
2. 按 7 个维度补全（目标 / 范围 / 输出格式 / 验收 / 边界 case / 思考过程 / 失败处理）；
3. 输出**变动摘要** + 完整的**增强后 prompt**；
4. 等你确认后再执行——不会自动跑。

## 为什么需要

- 写得太短的提示词常常让 LLM 跑偏，但每次手动补"验收标准/边界 case/输出格式"又很烦。
- 不同任务类型（修 bug vs 写测试 vs 重构）需要补的维度不同，统一模板效果差。
- Claude Code 和 Codex 的 skill 机制已经收敛兼容（参见[官方说明](https://simonwillison.net/2025/Dec/12/openai-skills/)），写一份就能两边用。

## 安装

```bash
git clone https://github.com/<your-github>/prompt-enhancer.git
cd prompt-enhancer
./install.sh
```

脚本会自动检测 `~/.claude/skills/` 和 `~/.codex/skills/`，
**有哪个就装到哪个**，没有的跳过。

## 用法

### Codex CLI

```
$prompt-enhancer 帮我修一下登录页 401 的 bug
```

### Claude Code

直接告诉助手用本 skill：

```
让 prompt-enhancer 处理这段需求：帮我修一下登录页 401 的 bug
```

### 输出示例

````
【本次增强】
- 任务类型：fix（依据：包含"修一下" + "bug"）
- 补充维度：范围、输出格式、验收、边界 case、思考过程、失败处理
- 修正点：原文未指明 401 是前端误判还是后端真鉴权失败 → 要求先复现定位
- 保留点：用户对"修登录 401"这一核心目标的表达

【增强后 prompt】
```
目标：现象是登录后跳转时收到 401，期望是登录成功后正常进入主页。

范围：先复现 → 定位是前端 token 处理 / 后端鉴权中间件 / cookie 配置中的哪一层。
不要顺手重构周边的鉴权代码。

输出：1) 根因分析（2-3 段）；2) 修复 diff；3) 一个回归测试用例。

验收：1) 登录后跳转主页不报 401；2) 现有测试不挂；3) 新增测试覆盖此场景。

边界 case：token 过期、跨域 cookie、并发刷新 token、刷新失败回退到登录页。

思路：先列 2-3 个根因假设并逐一排除，再下手修。

失败处理：复现不出 → 请补复现步骤；根因不明 → 标 ⚠️ 不要硬猜。
```

是否以此执行？你可以复制后修改再确认。
````

## 个人化扩展

仓库提供 `personal-overrides.md.example` 作为可选覆盖层。复制并编辑后启用：

```bash
cp ~/.claude/skills/prompt-enhancer/personal-overrides.md.example \
   ~/.claude/skills/prompt-enhancer/personal-overrides.md

cp ~/.codex/skills/prompt-enhancer/personal-overrides.md.example \
   ~/.codex/skills/prompt-enhancer/personal-overrides.md
```

然后编辑这两份文件，加你自己的偏好（中文输出、思考流程、检索强制、验证强制等）。
优先级：`personal-overrides.md` > `references/<type>.md` > `SKILL.md`。

升级（`./install.sh` 重跑）时，已经存在的 `personal-overrides.md` **会被保留**，不会覆盖。

## 目录结构

```
prompt-enhancer/
├── skill/
│   ├── SKILL.md                    # 主入口 + 工作流
│   ├── references/                 # 8 类任务的专属模板
│   │   ├── implement.md
│   │   ├── fix.md
│   │   ├── investigate.md
│   │   ├── refactor.md
│   │   ├── document.md
│   │   ├── review.md
│   │   ├── test-writing.md
│   │   └── performance.md
│   └── personal-overrides.md.example
├── install.sh
├── uninstall.sh
├── README.md
└── LICENSE
```

## 升级

```bash
cd prompt-enhancer
git pull
./install.sh
```

## 卸载

```bash
cd prompt-enhancer
./uninstall.sh         # 会询问是否保留 personal-overrides.md
./uninstall.sh --force # 跳过询问，全部删除
```

## 贡献

欢迎 issue 和 PR。改 `references/<type>.md` 的话注意保持每个文件 30-60 行，太长会喂不下 LLM context。

## 设计取舍（FAQ）

**Q：为什么不做 `/enhance` slash command？**
A：Codex 的 `~/.codex/prompts/` 已被官方 deprecated，未来都迁移到 skills。
统一走 skill 路线一份代码两边用。

**Q：为什么不内置任务分类脚本？**
A：跨平台脚本意味着 Bash/Python/Node 依赖问题。LLM 读完 SKILL.md 后自己分类更可靠且 0 依赖。

**Q：为什么不调用外部 LLM 做增强？**
A：本 skill 跑在 LLM CLI 里，再调一次 LLM 是代码重复。

**Q：为什么是 implicit + explicit 都支持？**
A：description 写明"仅在显式调用时触发"，避免常规对话误激活。
显式调用 Codex 用 `$prompt-enhancer`，Claude Code 通过 Skill 工具触发。

## 许可证

MIT。详见 [LICENSE](./LICENSE)。
