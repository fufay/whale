# Whale 移植 · 工作交接（HANDOFF）

> **这是当前状态，不是规则。** 规则看 `AGENTS.md`；决策看 `DECISIONS.md`；细节看 `docs/README.md`。
> 每次开工先读本文件，收尾必须更新本文件。目标 1–2 页，不写过程流水账。

**最后更新**：2026-12-21
**仓库**：`Common/whale` · 分支 `main` · 本次 HEAD 以 `git log` 为准（历史已压缩为「自足单体提交 + 后续修复提交」，不再是 §2 记录的 10-24 那批短哈希）
**工作树**：`git status` 为准；`hostcore/**` 有改动时须 `place-host-app` 同步（本轮只改 `hostcore/core-recipe.json`，未动 `hostcore/app/**`；`assert-resfile-sync` 19 件仍同步）
**核心树口径**：以 `hostcore/core-recipe.json` 为准，当前读数 **`0.3.0-rc.4+whale.1`**（2026-12-21 升 0.3.0-rc.4，见 §0.23；上一版 0.3.0-alpha.1+whale.2 见 §0.21）
**运行时口径（2026-11-24 起）**：端侧 Node **v26.13.1**（`libnode.so.147`，modules=147 / V8 14.6），见 §0.13 与 `docs/141`
**签名口径**：开发包默认用 365 天无 ACL 调试 Profile（`dist/signing/dev-profile/whale-dev-debug.p7b`，见 `docs/125` §八）

## 0.24 2026-12-21：发布 **v1.1.16 / 1010016**（核心 `0.3.0-rc.4+whale.1`）

- **内容（覆盖本轮全部工作）**：
  ① 核心 `0.3.0-alpha.1+whale.2` → **`0.3.0-rc.4+whale.1`**（用户 2026-12-21 指示对齐；上游 rc.1–rc.4、无 0.3.0 正式版，D-031；见 §0.23 与 `docs/148`）；
  ② 契约 170 → 172（+`userQuestions/{holdTimeout,watchTimeout}`）；可选 bundle 21 → 19（CUA 改默认接入，OHOS 不适用）；`dsh` 直接依赖 99 → 98；Cordis 4.2.1；已启用 15 个可选 bundle 全部仍在，profile 未改；
  ③ 21 处注入补丁零返工、门禁 159/0；真机重启后验收正常（§0.23）。
- **版本号**：`AppScope/app.json5` → **1.1.16 / 1010016**。
- **发布件**：`dist/release/whale-unsigned.hap` **358,221,103 B**，sha256
  `fd9a0a1a83ac69a8ed989e4cde496cffcfd4fa00f294ccacb830551f55548197`（120 条目全 STORED、无签名残留；
  `module.json` = 1010016 / 1.1.16、buildMode=release；内嵌容器 `dsh-core-0.3.0-rc.4+whale.1` sha `8a62a42c…` 一致；
  旧件备份 `dist/release/whale-unsigned.hap.1.1.15-bak`）。由 `--build-mode release` 产物去签名重打包而来。
- **发布（2026-12-21，已上传并核对）**：
  - GitHub <https://github.com/fufay/whale/releases/tag/v1.1.16> —— release id 490712268，资产 id 914028523，
    358,221,103 B，`digest: sha256:fd9a0a1a…` 与本地逐位一致；
  - AtomGit <https://atomgit.com/Kevin911/whale/releases/tag/v1.1.16> —— 资产 id 466388，358,221,103 B，
    `digest: sha256:fd9a0a1a…` 与本地逐位一致；
  - 源码已推两端 `main`（`1415b7b..89c6484`，tag `v1.1.16` 指向 `89c6484`）；README 下载表已指向 v1.1.16。

## 0.23 2026-12-21：核心升级 `0.3.0-alpha.1+whale.2` → **`0.3.0-rc.4+whale.1`**（对齐上游最新 RC）

- **上游**：用户 2026-12-21 指示「对齐」，并说明 dsh 长时间无正式版（“下面就是 0.4.0-alpha 了”）。查 npm：`latest`/`next` = **0.3.0-rc.4**（12-17 20:17 CST），`alpha` 仍 `0.3.0-alpha.1`，0.3.0 正式版未发。上游 6 天内连出 rc.1（12-12）→ rc.2（12-14）→ rc.3（12-16）→ rc.4（12-17）。见 `DECISIONS.md` D-031。
- **换核**：`coreVersion` → `0.3.0-rc.4+whale.1`；手动 npm install（`@deepseek-ai/*` 386 包）→ `pack-core --skip-install --place-in-app`；**21 处注入零返工**，一次通过。树 255.6 MB / 19,440 文件。
- **功能面（`docs/146` 已同步）**：可选 bundle 21 → **19**（−`dsh-cua-bundle` −`dsh-cua-mcp`；CUA 改由 `dsh-web-app/cua.patch.yml` 默认接入，但 OHOS 上 `ui-cua` 平台禁用 ⇒ 无 `cuaEnabled` ⇒ CUA 运行时不挂载）；`dsh` 直接依赖 99 → 98；Cordis 4.2.0-alpha.4 → 4.2.1；已启用 15 个可选 bundle 全部仍在，profile **未改**。
- **契约**：170 → **172（+2 / −0）**：新增 `userQuestions/{holdTimeout,watchTimeout}`（后者流式可取消），零改名/零形状变化；`Endpoints.ets` 重生成（172/21/15）、`CompatIndex.ets` 加 `0.3.0-rc.4` 行并置 SUPPORTED_VERSIONS 首项；`compat-drift` exit=0（172/172）。
- **契约外**：rc.2 上游修「旧 profile 弃用 `agents` 配置致启动失败」（= `docs/147` §七 的坑）；端侧 `migrateRemovedConfigKeys()` 与 `dsh-session` 子路径垫片（21 处）**均保留**。
- **产物**：核心容器 `dsh-core-0.3.0-rc.4+whale.1` **87,337,276 B / 24,428 条目**，sha256 `8a62a42c202060f17a6afb3d27e8ce7435637b9457b197eb6d00c004e790ece1`；本机验证件 `whale-verify-1.1.15-vc1010001.hap` **363,807,061 B**，sha256 `8e5f2aaf6ef95d2b5bff6cd984625d51a5740defaa4078b07deca331e26b51db`（121 条目全 STORED；内嵌容器 sha `8a62a42c…` 一致；`module.json` = 1010001 / 1.1.15、buildMode=debug；`libnode.so.147` 在），已 `hdc install -r`（vc 1010001）。
- **门禁**：补丁 159/0；resfile-core-zip / entrypoints / resfile-sync / parity / compat-drift(172/172) / arch / dead-code / feature-wiring / doc-refs / native-closure / office2pdf / ptc×3 / cli-shim 等全 exit=0。另抽查 4 个**既有红**（与本轮无关，详见 `docs/148` §四）：`check-denial-hints`、`check-tar-extract`、`check-compat-exemption`、`check-worker-jitless`（宿主 Node v26.15.0 报错文案变化）。
- **验收/未做**：① **已验收**：用户 2026-12-21 12:34 反馈重启后正常；设备核心树已切 `0.3.0-rc.4+whale.1`（12:33 解包），`node-output.log` 无 `startup failed`（唯一 `did not activate` 是既有的 `dsh-better-sidebar@0.33.0` import 失败）；② 三个旧版用户插件仍未升级（0.3 兼容版已有：`dsh-better-sidebar 0.35.1`、`dsh-config-manager 0.17.0`、`dshmarket 1.88.7`，待用户决定）；③ 本轮改动已提交并推送 **AtomGit + GitHub** `main`（`1415b7b`）；发布件见 §0.24（v1.1.16 / 1010016）。
- **回滚**：recipe 改回 `0.3.0-alpha.1+whale.2` → `pack-core --skip-install --place-in-app` → `build-verify-hap.sh`（旧树仍在 `dist/core/work/`）；`dshcompat` 两文件 `git checkout`。详见 `docs/148` §六。

## 0.22 2026-12-12：发布 **v1.1.15 / 1010015**（补 alpha.4 + 升 0.3.0-alpha.1 + 首启白屏修复）

- **内容（覆盖本轮全部工作）**：
  ① 核心 `0.2.3-alpha.3+whale.1` → `0.2.3-alpha.4+whale.2` → **`0.3.0-alpha.1+whale.2`**（见 §0.20/§0.21）；
  ② 启用官方**插件市场 Discover** 与**会话续跑** bundle（D-029，15/21）；
  ③ 0.3 首启白屏修复：Host 侧 profile 配置键迁移 + 核心树补回 `dsh-session` 的 `./surface`/`./fork`
     子路径导出（D-030；补丁 20 → **21 处**，门禁 159/0）；
  ④ 新增 `docs/146`（上游功能面 × 端侧可用性对照，随版本更新）与 `docs/145`/`docs/147` 换核记录。
- **版本号**：`AppScope/app.json5` → **1.1.15 / 1010015**。
- **发布件**：`dist/release/whale-unsigned.hap` **357,144,474 B**，sha256
  `91d577433766c91b19f6d025b20a2e9f4db038f90d638ea6382eb448882e75d0`（120 条目全 STORED、无签名残留；
  `module.json` = 1010015 / 1.1.15、buildMode=release；内嵌容器 `dsh-core-0.3.0-alpha.1+whale.2` sha
  `bedf8f0d…` 与 dist/core 一致；旧件备份 `dist/release/whale-unsigned.hap.1.1.14-bak`）。
- **本机验证件（当前装机）**：`whale-verify-1.1.14-vc1010001.hap` 362,737,948 B sha `4cdd1922…`（0.3.0+whale.2；vc 1010001）。
- **门禁**：补丁 159/0（21 处）；resfile-core-zip / entrypoints / resfile-sync / parity / compat-drift(170/170) /
  arch / dead-code / feature-wiring / doc-refs / native-closure 全 exit=0。
- **已知限制（用户同意先等）**：`dsh-better-sidebar@0.33.0`、`dsh-config-manager@0.13.0`、`dshmarket@1.88.0`
  尚未适配 0.3（具名导出缺失 / 版本范围不含 0.3）⇒ 暂不可用；等作者更新后重装。
- **发布（2026-12-12，已上传并核对）**：
  - GitHub <https://github.com/fufay/whale/releases/tag/v1.1.15> —— release id 479070620，资产 id 868158128，
    357,144,474 B，`digest: sha256:91d57743…` 与本地逐位一致；
  - AtomGit <https://atomgit.com/Kevin911/whale/releases/tag/v1.1.15> —— 资产 id 429125，357,144,474 B，
    `digest: sha256:91d57743…` 与本地逐位一致；
  - 源码已推两端 `main`（`ce9ac2e..5faa441`）；README 下载表已指向 v1.1.15。

## 0.21 2026-12-12：核心升级 `0.2.3-alpha.4+whale.2` → **`0.3.0-alpha.1+whale.2`**

- **上游**：0.3.0-alpha.1（2026-12-11）是 alpha 线功能大版本。新增 DeepSeek 会话导入+聊天模式、远程连接
  管理已登录设备；**性能面明确改进首页/插件页启动、会话初始化与流式更新、工作区文件搜索**（正对端侧卡顿方向）。
  详见 `docs/147`。
- **换核**：`coreVersion` → `0.3.0-alpha.1+whale.2`（首轮 `+whale.1` 装后白屏，见下「事故」；修复改树必须递增 `<n>` 才会重新解包）；npm install（661 包/1 分钟）→
  `pack-core --skip-install --place-in-app`。**20 处端侧注入补丁零返工**（alpha.4 新加的
  `dsh-util-file-operations` 三形态锚点在 0.3 继续命中）。
- **功能面（`docs/146` 已同步）**：官方可选 bundle 22 → **21**（移除 `dsh-deepseek-chat-import`、
  `dsh-client-ui-environment`；新增 `dsh-client-ui-exec-host`，端侧未启用）；直接依赖 98 → 99
  （+`dsh-latest-reminder`、`dsh-sdk-preset`、`dsh-client-ui-exec-host`）。已启用的 17 个 bundle 全部仍在，
  profile **未改**。
- **契约**：168 → **170（+2 / −0）**：新增 `agentPresets/composed`、`terminal/handBack`；零改名。
  `Endpoints.ets` 重生成（170/20/15）、`CompatIndex.ets` 加 0.3 行为首；`compat-drift` exit=0（170/170）。
- **事故与修复（首启白屏「核心未就绪」）**：0.3 首次装机后 Host 启动 fatal，两个原因 + 修复见 §0.21 下的
  「白屏事故」小节（`agent-loop.agents` 已被上游移除 ⇒ Host 侧 profile 迁移；`dsh-session` 子路径导出被删 ⇒
  pack-core 新增第 21 处注入补回 `./surface`/`./fork`）。**Host 已能正常启动（白屏已解决）**，但三个用户插件
  仍不可用（插件自身适配问题，非内核）：`dsh-better-sidebar@0.33.0` 需要 0.3 已删的具名导出
  `foldSurface/isSurfaceEligibleType`（其 0.34.0-alpha.4 去掉了该依赖但 peer 范围不含 0.3）；
  `dsh-config-manager@0.13.0`、`dshmarket@1.88.0` 版本范围不含 0.3 ⇒ 被 loader 跳过。等作者更新。
- **产物（`+whale.2` 终态）**：核心容器 `dsh-core-0.3.0-alpha.1+whale.2` **86,261,165 B / 24,375 条目**，
  sha256 `bedf8f0d8585106325d9360a6a105129a8cc0caaf4316f31e57f69cc44d6cec2`（树 254.2 MB / 19,400 文件）。
  本机验证件 `whale-verify-1.1.14-vc1010001.hap` **362,737,948 B**，
  sha256 `4cdd192265d964e5cbee01cc9c15fa71cf1f4774bfba900890f6b5ea3af339b6`，**已 `hdc install -r`（vc 1010001）**。
- **门禁**：补丁 **159/0**（21 处注入）；resfile-core-zip / entrypoints / resfile-sync / parity /
  compat-drift(170/170) / arch / dead-code / feature-wiring / doc-refs / native-closure 全 exit=0。
- **下一步**：用户**重启 WhaleX**（首启解包 2–4 分钟）后冒烟：① 关于页显示 `0.3.0-alpha.1+whale.2`；
  ② 首页/插件页启动、会话初始化、**流式与打字**体感；③ 新入口：DeepSeek 会话导入/聊天模式、远程连接设备管理；
  ④ 插件市场 Discover 与会话续跑继续可用；⑤ 回归 PTC/Office/文件面板/远程连接/终端（含「交还 Agent」）/
  模型目录/语音输入朗读。通过后再决定出不出 v1.1.15 发布件。
- **未提交**：本轮（alpha.4 两档 + 0.3.0）全部改动仍只在工作树，提交/推送待用户指示。
- **回滚**：若 0.3 冒烟仍失败，快速回滚 = recipe 改回 `0.2.3-alpha.4+whale.2` → `pack-core --skip-install --place-in-app`
  → `build-verify-hap.sh`（约 6 分钟；alpha.4 树仍在 `dist/core/work/`，见 §0.20）。

## 0.20 2026-12-12：核心升级 `0.2.3-alpha.3+whale.1` → **`0.2.3-alpha.4+whale.1`**

- **背景**：上游 alpha 线仍是最新 `0.3.0-alpha.1`（2026-12-11），但按用户决定**先补中间跳过的
  `0.2.3-alpha.4`**（2026-12-05）。alpha.4 的关键项正对"长会话/页面交互卡"：会话多·重试多·历史图片多时
  启动与会话加载更快、插件页更快、切换右栏标签/开合会话面板/输入区响应更快。详见 `docs/145`。
- **换核**：`coreVersion` → `0.2.3-alpha.4+whale.1`；npm install（brew node24 + npmmirror）→
  `pack-core --skip-install --place-in-app`。**补丁锚点返工 1 处**：上游把 `writeFileAtomic` 的原子发布
  从 `dsh-fs-local` 搬到 **`dsh-util-file-operations`** ⇒ 新增第三形态锚点（`hooks.linkFile ?? fs.link`），
  `pack-core` 改成"优先新文件、找不到回退旧文件"；门禁 ⑩ 组同步改校验新位置。其余 19 处零返工。
- **契约有破坏性改名**：167 → **168** 端点（+6/−5，净 +1），5 处是**搬到新命名空间**：
  `session/openWorkspacePath→desktopFiles/open`、`session/canOpenWorkspacePath→desktopFiles/canOpen`、
  `session/workspacePathApplications→desktopFiles/applications`、`session/modelCatalog→models/catalog`、
  `session/initializeDefaultModel→models/initializeDefaultModel`；新增 `workspace/archiveAllSessions`。
  已修 `Aliases.ets`（`MODEL_CATALOG_ENDPOINT`）与 `gen-compat-endpoints.mjs` 能力表，重生成
  `Endpoints.ets`/`CompatIndex.ets`；`compat-drift` exit=0（168/168）。
- **alpha.4 新 bundle 处理（用户 2026-12-12 决定）**：**启用** `dsh-experimental-plugin-market-bundle`
  （插件市场 Discover）与 `dsh-session-auto-resume`（会话续跑）⇒ coreVersion 递增 **`+whale.2`**（启用数
  13→15/22）；`dsh-client-ui-environment` 仍不启用（端侧无 SSH/执行环境面）；`cua-*` 上游只支持
  macOS/Windows（不适用）。功能面对照表见 **`docs/146`**（此后每次换核必须更新该表，规则已写进 `AGENTS.md`）。
- **产物（`+whale.2` 终态）**：核心容器 `dsh-core-0.2.3-alpha.4+whale.2` **81,372,951 B / 23,885 条目**，
  sha256 `927ce7c4bf82bf3923f4ee89499594e4cf625b6c2dfa82e737cdac0292351eb3`（树 243.8 MB / 19,019 文件）。
  本机验证件 `whale-verify-1.1.14-vc1010001.hap` **357,842,869 B**，
  sha256 `49bba41f232bd256877321d55ee4418d528dee2cac2459f365ce0615271b7b2a`，**已 `hdc install -r`（vc 1010001）**。
  （`+whale.1` 容器与验证件已被自动清掉/覆盖，回退见 `docs/145` §六。）
- **门禁**：补丁 155/0；resfile-core-zip / entrypoints / resfile-sync / parity / compat-drift(168/168) /
  arch / dead-code / feature-wiring / doc-refs / native-closure / office2pdf / ptc×3 / cli-shim 全 exit=0。
- **坑（本机已复现）**：`pack-core` 自动 `npm install` 在非 Windows 宿主不可用（npm 路径被加引号 +
  `shell:false` ⇒ `exit=null`）。流程仍是**手动在 STAGE 目录跑 npm-cli.js，再 `--skip-install`**。
- **下一步**：等用户**重启 WhaleX**（首启解包 2–4 分钟）后冒烟 `+whale.2`：① 关于页显示
  `0.2.3-alpha.4+whale.2`；② 长会话流式/打字体感；③ **插件页出现「Discover/插件市场」**；
  ④ **Host 重启后被中断会话出现续跑提示**；⑤ 回归 PTC/Office/文件面板/远程连接/终端/模型目录（`models/catalog`）。
  通过后再决定：出不出 v1.1.15 发布件、要不要升 `0.3.0-alpha.1`。
- **未提交**：本轮 alpha.4 换核 + 本文件/docs/145/docs/146/AGENTS 的改动都只在工作树（另有上一轮遗留的
  144 号文档等未提交内容），提交/推送待用户指示。

## 0.19 2026-12-04：长对话卡顿归因（只归因，未修）

- **结论**：卡在「聊天页挂载内容只增不减」+「渲染主线程单线程」。与 GPU、与 jitless **无关**
  （页内基准 floatLoop 22520 / fib18 19067 与 `node` JIT 重合；`--jitless` 是宿主 Node 的安全前提，**别动**）。
- **关键判据**：`maxMessages` 500→120→80 在 81 个会话里 69 个结果**完全相同**（真正闸门是
  `turnWindow.minMessages=50/minTurns=2`）；强制刷新后主进程 CPU 100–122% → 50–75%，而期间常数未变
  ⇒ 改善来自「清掉旧页面状态」。
- **修复顺序**：挂载上限（丢最老轮次） > 当前消息增量 markdown > containment/虚拟滚动
  （行内挂弹层，`contain:paint` 会裁剪、`contain:layout` 会改定位基准）。细节与测量方法见 `docs/144`。
- **本机残留**：`cores/<ver>/…/dsh-api-session-controller/lib/client.js` 的 `maxMessages` 被改成 `80`
  （实验残留，**无实际效果**），重新出包即覆盖；还原脚本在工作区 `tmp/lag-probe/backup/revert.sh`。
  页内探针已摘除，`dist/index.html` 855 B 原样。

## 0.18 2026-12-01：发布 **v1.1.14 / 1010014**（dsh 0.2.3-alpha.3 + 语音只走官方云端 + WebView 回环启动 URL）

- **内容**：§0.17 的全部换核/语音改动，外加 §0.17 冒烟首轮发现的**语音输入不可用**修复（D-028）：
  WebView 启动 URL 从 Host 广播的局域网地址改写为回环 `http://127.0.0.1:<port>`（安全上下文），
  `KEY_HOST_URL`/token 持久化与远程连接广播不受影响。ArkTS 无全局 `URL`，解析是手写的。
- **版本号**：`AppScope/app.json5` → **1.1.14 / 1010014**（本机验证件仍是 vc 1010001，不随发版）。
- **发布件**：`dist/release/whale-unsigned.hap` **351,773,102 B**，sha256
  `7612b618f4fa1592390229990ee5ce59ff6803836208fd84896d4e01ad33a4dd`（**120 条目全 STORED、无签名残留**；
  `module.json` = 1010014 / 1.1.14、`buildMode=release`；内嵌容器 `dsh-core-0.2.3-alpha.3+whale.1` sha
  `05e47ba5…` 与 dist/core 一致；旧件备份 `dist/release/whale-unsigned.hap.1.1.13-bak`）。
- **本机验证件**：`dist/signing/dev-profile/whale-verify-1.1.13-vc1010001.hap` 357,333,536 B sha
  `c97fcb7c…`（已装机；回环修复版，二次冒烟通过）。
- **门禁**：补丁 155/0；resfile-core-zip / assert-core-entrypoints / assert-resfile-sync / parity /
  compat-drift(167/167) / arch-check / dead-code / feature-wiring / doc-refs 全部 exit=0。
- **发布（2026-12-01，已上传并核对）**：
  - GitHub <https://github.com/fufay/whale/releases/tag/v1.1.14> —— release id 464907151，资产 id 817804055，
    351,773,102 B，`digest: sha256:7612b618…` 与本地逐位一致；
  - AtomGit <https://atomgit.com/Kevin911/whale/releases/tag/v1.1.14> —— 资产 id 387111，351,773,102 B，
    `digest: sha256:7612b618…` 与本地逐位一致；
  - 源码已推两端 `main`（`f51c52d..3e5d3c2`）；README 下载表已指向 v1.1.14。

## 0.17 2026-12-01：核心升级 `0.2.3-alpha.2+whale.3` → **`0.2.3-alpha.3+whale.1`** + 语音只走官方云端

- **范围**：alpha.3 换核；按 D-027 **语音输入/朗读只接 DeepSeek 官方云端 API**（账号计费），删除 DSHM 本地语音链；
  启用官方 `voice-input`/`read-aloud`/`connectors`/`timeline` 四个 optional bundle。详见 `docs/143`。
- **预检**：`dist/alpha3-precheck/report.md`（tarball sha256 比对 + 20 处补丁锚点核对，全部命中）；
  `dsh` 直接依赖 93→96（+connectors/+office-frame-forwarding/+read-aloud-bundle）。
- **换核**：`coreVersion` → `0.2.3-alpha.3+whale.1`；npm-install（brew node24 + npmmirror，约 3 分钟）→
  `pack-core --skip-install --place-in-app`；**20 处注入 0 返工**（语音 3 处随本地链删除）。
- **树体积**：242.4 MB / 18,768 文件（上一版 544.8/57,955；旧树跨轮增量复用导致 nest 未去重）；
  容器 `dsh-core-0.2.3-alpha.3+whale.1-openharmony-arm64.zip` **80,899,609 B**，sha256
  `05e47ba5993115bfc8f69f36db59dbcaa85fa44952eed932ac99ca49e83e9e9c`。
- **写死的删除**：`hostcore/speech-{provider,models}/`、`entry/src/main/ets/speech/`、sherpa HAR 与
  `libonnxruntime/libsherpa*`（17.4 MB）、`tools/assert-speech-syntax.mjs`、pack-core 3 个语音补丁；
  profile 删手插 4 行语音 rows、禁用 `speech-to-text-sensevoice`、覆盖默认 provider 为 `deepseek-asr`/`deepseek-tts`。
- **契约**：166→**167** 端点（+1 `subagents/selectModelByUser`，零形状变化）；`Endpoints.ets`/`CompatIndex` 已更新。
- **门禁**：补丁 **155/0**；entrypoints/resfile/parity/compat-drift(167/167)/arch/dead-code/native-closure/
  feature-wiring/office2pdf/ptc×3/skill-sync/cli-shim/resfile-sync 全 exit=0；`check-layout-fixtures` exit=3（缺 CLT env）。
- **验证件**：`whale-verify-1.1.13-vc1010001.hap`（已 `install -r`；versionName 仍 1.1.13，发版前再升 1.1.14）。
- **下一步**：→ §0.18（2026-12-01 真机冒烟通过并发 v1.1.14）。

## 0.16 2026-11-24：发布 **v1.1.13 / 1010013**（Node 26 + 0.2.3-alpha.2 + 远程连接）

- **本版内容（一次发版覆盖三轮工作）**：
  ① 端侧 Node 24.21.0 → **v26.13.1**（`libnode.so.147`，见 §0.13 / `docs/141`）；
  ② dsh 核心 `0.2.2-rc.5+whale.2` → **`0.2.3-alpha.2+whale.3`**（含 alpha.2 换核、PTC 导出面、三方插件
     `requestRejection` 兼容垫片、Office 端点 auth、ArkWeb 缓存，以及本版新增的**官方「远程连接」**：Host 绑局域网
     IPv4 + `pack-core` 补丁 ⑲ 恢复设置节 + 6 个 HAP 端点按来源收紧，见 §0.14/§0.15 / `docs/142`）；
  ③ 版本号：`AppScope/app.json5` → `1.1.13 / 1010013`。
- **发布件**：`dist/release/whale-unsigned.hap` **461,082,299 B**，sha256
  `d48246caa2b5f8a3ece80ce9d2a326e5758081d4bf35340fda567152a5e2a432`（124 条目全 STORED、无签名残留；
  内嵌容器 `dsh-core-0.2.3-alpha.2+whale.3` sha256 `d90141f6…` 一致；`module.json` versionCode 1010013 / versionName 1.1.13）。
- **本机验证件**：`dist/signing/dev-profile/whale-verify-1.1.12-vc1010001.hap`（463,522,039 B，sha `83e97d79…`，已装机；
  vc 1010001 用于覆盖安装，**不是发布件**）。
- **发布（2026-11-24，已上传并核对）**：
  - GitHub <https://github.com/fufay/whale/releases/tag/v1.1.13> —— 资产 id 786163755，461,082,299 B，
    `digest: sha256 d48246ca…`（与本地逐位一致）；
  - AtomGit <https://atomgit.com/Kevin911/whale/releases/tag/v1.1.13> —— 资产 id 358192，461,082,299 B，
    `digest: sha256 d48246ca…`（与本地逐位一致）；
  - 源码已推两端 `main`（`d82d1c7..0d2639c`）。
- **回退**：`AppScope` 回 `1.1.12 / 1010012`、核心树回 `+whale.2`、`--host` 回 `127.0.0.1` 后重出包（详见 `docs/141` §六 / `docs/142` §十一）。

## 0.15 2026-11-24：启用官方「远程连接」（`+whale.2` → **`+whale.3`**）

- **用户决定**：同步官方功能优先——本地"只绑回环"的策略让位（明确了 Host 可暴露到同网段，靠官方配对审批兜底）。
- **根因（两条叠加）**：① `dsh-client-remote-connection` 客户端 `apply()` 首行 `if(`dshDesktop`in globalThis)return;`，
  而我们的 `WebApp.ets` `DESKTOP_CARRIER_JS` 为账号菜单注入了 `globalThis.dshDesktop={protocolVersion:1}` ⇒ 设置节永不注册；
  ② Host 启动参数写死 `--host 127.0.0.1` ⇒ `deployment()` 判 `unreachable-host`。详见 `docs/142` §十一。
- **改动**（`hostcore/app/main.js`）：`BIND_HOST`（局域网 IPv4 优先、回环兜底）+ `probeBindable()` 预检回退 +
  `--trusted-host` 双声明 + `startLoopbackBridge()`（`127.0.0.1` → `BIND_HOST` 纯 TCP 桥，dsh 监听后起；供 ArkTS
  就绪探测与旧回环接线） + **6 个 HAP 端点改为 `auth: selfOnlyAnonymous`**（本机自连才匿名，局域网来源回落 cookie 栅栏，
  否则 `/dshm-python/exec` 等于对同网段开放 RCE）+ `runtimeFacts().listenAddress` 用实际绑定地址。
- **核心树补丁**：`pack-core` 新增 ⑲ `patchRemoteConnectionDesktopGate()`（标记 `DSHM_REMOTE_CONNECTION_DESKTOP_GATE`），
  门禁扩到 **177 条**（+4），`--self-test` **167/0**。另 `Index.ets` 不再把非回环监听判 warn。
- **产物**：新容器 `dsh-core-0.2.3-alpha.2+whale.3-openharmony-arm64.zip` = **169,428,829 B / 64,959 条目**，
  sha256 `d90141f695e260b54d22faf1a9f28971eac4a543b27aa1f4b1c5bd6a3c7c981b`；验证件
  `whale-verify-1.1.12-vc1010001.hap`（vc 1010001 覆盖安装）已装机，等用户重启验收。
- **验收口径**：设置 → 应出现「远程连接」；「访问地址」= `http://192.168.1.60:3122`（换 Wi-Fi/IP 后需重启应用重取）。
  **两条"直接登录"通道不需要审批**：二维码（一次性凭据，用掉/过期即失效）与「复制登录链接」（内含启动 token，
  重启服务失效）——拿到任一个的浏览器直接获得完整访问权限（2026-11-24 用户实测：手机扫码 / 另机打开带 token URL
  都直接进入，本机无配对申请，属官方设计）。**配对申请是独立第三条通道**：另一台设备打开**裸地址**
  （`http://IP:3122/`，无 token）→ 登录页「申请配对」→ 对方显示配对码等待，本机「设置 → 远程连接」出现
  「配对申请」→ 核对配对码批准后自动登录。详见 `docs/142` §11.5。
- **回退**：`--host` 改回 `127.0.0.1`（或撤掉 ⑲ 调用 + coreVersion 回 `+whale.2`）重出 HAP 覆盖装。

## 0.14 2026-11-24：核心升级 `0.2.2-rc.5+whale.2` → **`0.2.3-alpha.2+whale.1`**

- **前置**：端侧 Node 已升 v26.13.1（§0.13），本版 `engines ^24.22.3 || >=26.13.1` 正好满足。
- **预检**（`dist/alpha2-precheck/report.md`）：`dsh` 依赖 91→93（+timeline/+cua-mcp/+session-persistence-sqlite，−personalized-recommendations）；dsh-base 组合行 +3/−1；dsh-web-app 组合行 +13/−2；24 个预检包中 18 个 `lib/*.js` 有实质变化 ⇒ 锚点是主要风险。
- **动作**：`coreVersion` → `0.2.3-alpha.2+whale.1`；手动 npm install（697 包 / 2 分钟）→ `pack-core --skip-install --place-in-app`。**补丁锚点返工 1 处**：alpha.2 重写 `parseSubagentChatAddress` ⇒ armor ③ 在 `tools/pack-core.mjs` 新增"alpha.2 形态"分支（函数头整段重锚，armor 兜底 + 保留上游新逻辑）；其余 21 处注入全命中。
- **产物**：core zip **169,427,856 B / 64,959 条目**，（压缩后 161.6 MB）sha256 `e7b347156cfec1b6…`；已 place-in-app（旧容器已清）。旧容器 `dsh-core-0.2.2-rc.5+whale.2`（sha `b715535c…`）仍在 `dist/core/`，可用于回退。
- **契约**：**158 → 166（+8 / −0，零形状变化）**：`actionCards/act`、`connectorAccounts/{cancel,start,watch}`、`permissionPresets/set`、`pluginRecommendations/describe`、`sessionStatus/{follow,mark}`（alpha.1 新功能面，ArkTS 侧未接入 ⇒ 只登记基线、不加能力映射、不改调用代码）。`Endpoints.ets` 已重生成（166 端点 / 20 流式 / 15 能力）；`CompatIndex.ets` 矩阵加 `0.2.3-alpha.2`；`compat-drift` **exit 0（期望 166 / 基线 166）**。
- **门禁**：补丁 **173/0**、self-test **163/0**；entrypoints/cli-shim/resfile-core-zip/resfile-sync/office2pdf/rg/exec/parity/ptc/native-closure/fetch-shim/arch/doc-refs/dead-code 全 exit 0。
- **验证件**：`dist/signing/dev-profile/whale-verify-alpha2-vc1010001.hap` = **463,496,654 B** sha256 `ecc5f095…`；HAP 内 resfile 容器 sha256 与 dist/core 一致；**已 `hdc install -r` 覆盖装机**（vc 1010001 / vn 1.1.12）。
- **真机冒烟发现 3 个问题（2026-11-24 13:20–14:00）**：① PTC 预设加载失败（已修，见下）；② 文件面板 HTTP 400 + ③ 插件市场 403「untrusted origin」——**同一根因**：DSH 0.2.3 删除了 `connection.requestRejection()`，而用户三方插件 `dsh-better-sidebar` / `dshmarket` / `dsh-whale-widget` 仍调用旧 API；已在 `hostcore/app/main.js` 加 `installPluginCompatShims(ctx)` 补回旧方法（不动用户插件），`assert-resfile-sync`/补丁门禁全绿，验证件 `whale-verify-alpha2-whale2b-vc1010001.hap`（463,496,651 B，sha `4273289a…`）**已重装**。
- **① PTC 预设加载失败** —— alpha.2 改了 `@deepseek-ai/dsh-ptc-runtime` 导出（`PORTABLE_RESERVED_WORDS`→`RESERVED_BINDING_WORDS`、移除 `DUNDER_MEMBER`）⇒ 我们的同进程 PTC 插件 import 失败；已修（本地重建便携保留字集合，保持 rc.5 语义），coreVersion → **`0.2.3-alpha.2+whale.2`**，新容器 sha256 `3a49b1df…`，验证件 `whale-verify-alpha2-whale2-vc1010001.hap` sha `ad528e2d…`，**已重装**；② **文件面板 HTTP 400** —— 来自用户自装第三方插件 `dsh-better-sidebar`（`/sidebar/api/*` 等接口不在本仓/核心树），处置见 `docs/142` §七。
- **④ Office 预览（doc/ppt）`conversion failed (HTTP 401)`**：alpha.2 给 `webServer.register` 增加逐路由 auth 默认 `required` ⇒ `dshm-office2pdf` 宿主插件的进程内 Node fetch 被挡 401；已把 main.js 里自注册的 **6 个 HAP 端点**标 `auth: anonymous`（自带 token/路径白名单，Host/Origin 栅栏仍生效），验证件 `whale-verify-alpha2-whale2d-vc1010001.hap`（463,504,848 B、sha `8f74d86c…`）已装机。
- **下一步（用户执行）**：**重启 WhaleX** → 「关于/dsh 版本」应显示 `0.2.3-alpha.2+whale.2` → 复验 PTC / Office 预览（doc/ppt）。
- **回退**：`coreVersion` 改回 `0.2.2-rc.5+whale.2` → 旧容器放回 resfile → 重出 HAP 覆盖装。

## 0.13 2026-11-24：端侧 Node 24.21.0 → **v26.13.1**（`libnode.so.147`）

- **动机**：DSH `0.2.3-alpha.1` 起 `engines.node = ^24.22.3 || >=26.13.1`；用户判断上游今后按 26 线走 ⇒ 直接迁 26，不再走 24.22.3。
- **产物**（`Common/node-ohos-build`，D-006/D-007、docs/14）：v26.13.1 本机构建，2h07m、0 error；未 strip 158,927,552 B sha `3fb1638c…`，**strip+重签 128,133,348 B sha `4172f5bf…`**（进 HAP 用这份）；SONAME `libnode.so.147`、NEEDED 仅 libc、`--jitless` 冒烟通过。
- **Whale 改动**：`entry/libs/arm64-v8a/libnode.so.137` → **`libnode.so.147`**（旧件备份 `dist/rollback/libnode.so.137.node24.21.0`）；`entry/src/main/cpp/CMakeLists.txt` 四处候选加 `.147`；`hostruntime/src/main/cpp/dshhost.cc` 候选 `{.147,.137,.127}`；`node-headers` 同步 26.13.1 并**重编 `libdshhost.so`**（清 `entry/build`+`entry/.cxx`）；重跑 `tools/collect-libvips.mjs`（104 处 NEEDED 改写，libpty/libsharp 闭包 → `.147`）。
- **产物核验**：HAP 内只有 `libnode.so.147`（无 .137 残留）；koffi/office2pdf_ext/python_runner/system 的 `NEEDED` 均 `.147`；`check-native-closure` **PASS**；`check-resfile-core-zip` / `assert-resfile-sync` PASS（核心树未动）。
- **验证件**：`dist/signing/dev-profile/whale-verify-1.1.12-vc1010001.hap` = 449,166,879 B，sha256 `f570a2e6…`；**已 `hdc install -r` 装机**（设备 vc 1010001 / vn 1.1.12）。
- **真机验收（2026-11-24 12:58，用户执行）**：重启后 7 项冒烟**全部正常** —— 启动/版本页、普通对话、`web_search`、Office 预览、终端/bash、图片附件。设备 `node-output.log` 权威读数：`platform=openharmony arch=arm64`、`"node":"26.13.1"` ⇒ 端侧确实跑在 Node 26.13.1 上。
- **下一步**：① 按 `AGENTS.md`「运行时实验转正门槛」做一次**系统重启**后再启动（仍未做）；② 决定是否提交本轮仓库改动；③ 之后可开始 DSH `0.2.3-alpha.2` 换核（engines 门槛已满足）。
- **回退**：还原 `.137` + `git checkout` 两个源文件 + 用 24.21.0 头文件重同步 + 清 `entry/build` 重出 HAP（步骤见 `docs/141` §六）。
- **新坑**：① `llvm-strip` 后必须 `ohos-selfsign sign`，否则加载器报假的 `_ZN4node5StartEiPPc symbol not found`；② 换 .so 必须清 `entry/build`/`entry/.cxx`，否则旧 `.137` 中间物会一并打进 HAP（571 MB）；③ 换 Node 版本后必须重跑 `collect-libvips` 改第三方闭包。

## 0.12 2026-11-22（v1.1.12）：核心升级 `0.2.2-rc.4+whale.1` → `0.2.2-rc.5+whale.1`

- **上游 rc.5 已是 `latest`**（`next`/`latest` 都是 rc.5；另有 `0.2.3-alpha.2` 开发线）。
- **预检**（`dist/rc5-precheck/report.md`）：依赖 91→91 无增删；补丁目标包**仅 `dsh-base/cordis.patch.yml` 有内容变化**
  （`web` 行删掉 `searchProvider`），我们 `fs-sandbox` 行锚点**原样在** ⇒ 22 处注入零返工；typert 契约不变（158 端点）。
- **功能性变更**：web 搜索提供方改为**按模型路由自动选择**（DeepSeek 路由走 legacy Messages 搜索，其它走 Search API）；
  `dsh-tool-web` 传 `llmProvider`、`dsh-web-search-deepseek` 解析改进。⚠ 本版唯一需真机验的行为变化是 **`web_search`**
  （profile 未固定 `searchProvider`；失败则在设置页固定为 DeepSeek Search API，或在 profile 给 `web` 行钉回）。
- **动作**：`coreVersion` → `0.2.2-rc.5+whale.1`；`AppScope` → 1.1.12 / 1010012；手动 npm install（2 分钟 / 598 包）→
  `pack-core --skip-install --place-in-app`。
- **产物**：core zip **147.9 MB / 58,749 条目 / sha `a72d4d35…`**（resfile 已 place、旧容器清）；
  本机验证件 `whale-verify-1.1.12-vc1010001.hap` **442,484,567 B** sha `3efdf9df…`（已 install -r）。
- **门禁**：补丁 **166/0**、`--self-test` PASS；resfile-core-zip / entrypoints / resfile-sync / office2pdf-wiring /
  rg-selfsigned / exec-fix / cli-shim / parity / ptc-wiring / native-closure / fetch-shim / arch-check /
  doc-refs / dead-code 全 exit 0；`compat-drift` **158 端点 / 零漂移**。
- **附**：本次 npm install 直接依赖集合与 rc.4 相同（598 个包），但 **349 个版本变化** —— `@deepseek-ai/*` 定向升级 +
  `^` 范围内传递依赖自然漂移（如 `@aws-sdk/*` 补丁号 +1）；核心树条目 58,477→58,749、解包 492.9→496.8 MB。
- **web_search 抖动修复（同日，`coreVersion +whale.2`）**：真机实测 rc.5 默认「自动选择」在 DeepSeek 路由上走
  `deepseek-official`（Messages 搜索），单次成功率约 2/3 —— 模型偶尔不触发服务端 `web_search_20250305` 工具 ⇒
  响应无 `web_search_tool_result` 块 ⇒ 上游抛 `WEB_PROVIDER_ERROR` 且**不重试**；`dsh-tool-web` 多 query all-or-nothing
  又放大失败率。⇒ 新增第 23 处注入 `patchWebSearchRetry()`：仅对该错误重试，最多 3 次尝试（`signal.aborted` 即放弃）。
  门禁新增 ⑱ 组（7 条判据）+ M13 负测试：**173/0**、`--self-test` **163 用例 / 0 不合格**。
  core zip 换 `+whale.2`（147.9 MB / 58,748 条目 sha `b715535c…`）；验证件 `whale-verify-1.1.12-vc1010001.hap`
  **442,484,568 B** sha `5784fe9a…`（已装机）。**用户实测重试版第一轮不再失败。**
- **发布**：v1.1.12 / 1010012 已发 GitHub + AtomGit（`whale-unsigned.hap` **440,107,760 B** sha `911d541e…`；AtomGit size/digest 已核对）。
- **待办**：无。
- 细节：`docs/140`。

## 0.11 2026-11-18（v1.1.11）：核心升级 `0.2.2-rc.3+whale.1` → `0.2.2-rc.4+whale.1`

- **预检**（`dist/rc4-precheck/report.md`）：rc.4 是修复版 —— DeepSeek 流式拒答错误码
  `MALFORMED_RESPONSE` → 新增 **`CONTENT_REFUSED`**（+ liveshare 的 `ELECTRON_RUN_AS_NODE` 继承，与端侧无关）。
  依赖 91→91 无增删；**18 个补丁目标包除 `package.json` 外逐字节一致 ⇒ 22 处注入零锚点返工**；
  typert 契约不变（158 端点）；`official-bundles` 仅版本号变 ⇒ 无新 bundle。
- **动作**：`coreVersion` → `0.2.2-rc.4+whale.1`；`AppScope` → 1.1.11 / 1010011；
  手动 `npm install`（node24 的 npm，2 分钟 / 668 包）→ `pack-core --skip-install --place-in-app`。
- **产物**：core zip **147.0 MB / 58,477 条目 / sha `77d350ec…`**（resfile 已 place、旧容器清）；
  本机验证件 `whale-verify-1.1.11-vc1010001.hap` **441,485,146 B** sha `082d0a81…`（已 install -r）。
- **门禁**：补丁 **166/0**、`--self-test` PASS；resfile-core-zip / entrypoints / resfile-sync / office2pdf-wiring /
  rg-selfsigned / exec-fix / cli-shim / parity / ptc-wiring / native-closure / fetch-shim / arch-check /
  doc-refs / dead-code 全 exit 0；`compat-drift`（刷新 contracts.json 后）**158 端点 / 零漂移**。
- **真机验收（2026-11-18，用户实测正常 ✅）**：核心树切到 `0.2.2-rc.4+whale.1`；Office 预览 / grep / glob / 终端 / 插件页均正常。
- **发布**：v1.1.11 / 1010011 已发 GitHub + AtomGit（`whale-unsigned.hap` 439,109,043 B sha `a485bd04…`；AtomGit size/digest 已核对）。
- **待办**：无。
- 细节：`docs/139`。

## 0.10 2026-11-16（v1.1.10）：核心升级 `0.2.2-rc.2+whale.2` → `0.2.2-rc.3+whale.1`

- **预检**（`dist/rc3-precheck/report.md`）：rc.3 相对 rc.2 实质只新增 1 个可选/实验 bundle
  `dsh-deepseek-chat-import`（DeepSeek 聊天导出→workspace stored session，纯 JS、默认不启用）；
  **18 个补丁目标包除 `package.json` 外逐字节一致 ⇒ 22 处注入零锚点返工**；typert 契约不变（仍 158）。
- **动作**：`coreVersion` → `0.2.2-rc.3+whale.1`；`npm install`（node24 的 npm，4 分钟 / 668 包）→
  `pack-core --skip-install --place-in-app`；`AppScope` → 1.1.10/1010010。
- **产物**：core zip **147.0 MB / 58,474 条目 / sha `66f0a854…`**（resfile 已 place、旧容器清）；
  本机验证件 `whale-verify-1.1.10-vc1010001.hap` **441,476,957 B** sha `ff9d65c9…`（已 install -r）。
- **门禁**：补丁 **166/0**、`--self-test` PASS、resfile-core-zip / entrypoints / resfile-sync / office2pdf /
  rg-selfsigned / exec-fix / cli-shim / parity / ptc-wiring / native-closure / fetch-shim / arch-check /
  doc-refs / dead-code 全 exit 0；`compat-drift` 刷新 `contracts.json` 后 **158 端点 / 零漂移**。
- **坑（新）**：`pack-core` 内置 `npm install` 在设备上 `spawnSync` 返回 `exit=null`（被信号杀）⇒
  先手动 `npm install` 再 `--skip-install`（详见 `docs/138` §4）。
- **真机验收（2026-11-16，用户实测全部通过 ✅）**：核心树切到 `0.2.2-rc.3+whale.1`；Office 预览（docx/pptx/xlsx）正常；
  grep / glob 正负向正常；内置终端（zsh）交互 + Ctrl-C + exit 正常；bash 工具 `uname/python3/git` 正常；
  插件页「更多」出现新实验项 `DeepSeek 聊天导入`（默认关）。
- **发布**：v1.1.10 / 1010010 已发 GitHub + AtomGit（`whale-unsigned.hap` 439,100,717 B sha `e03125e8…`）。
- **待办**：`dsh-deepseek-chat-import` 是否启用（待产品决定，默认关）。
- 细节：`docs/138`。

## 0.9 2026-11-14（v1.1.9）：修 v1.1.8 的 Office 预览全崩（资源地址 armor 补丁漏 `.hostname`）

- **现象**：v1.1.8 侧栏点 doc/docx/ppt/pptx/xlsx **无反应**；宿主日志 `/api/workspaceFiles/*`、`/api/officeToPdf|officeKit/*` 自 11-12 11:45（rc.1）后 **0 次**。
- **根因**：`pack-core` 的 rc.2 压缩分支把 host 写成 `${h}`（URL 对象）而非 `${h}.hostname`
  ⇒ `dsh-client-resources.protocolOf()` 对任何 `dsh-resource://` 抛 `TypeError: host.toLowerCase is not a function`
  ⇒ `sidebar.right.pane.tab`（文档预览页签）崩溃。与用户当天装的 `dsh-obscura-skill` **无关**。
- **为什么门禁没拦住**：三处装甲的旧判据只查"标记/片段/上游原文"，坏形态三条全满足（已修，见下）。
- **修复**：`pack-core` 两处带 `.hostname`；门禁新增 2 条**语义判据** + 负测试 `M0`（坏形态塞回必须红）；
  `coreVersion` → `0.2.2-rc.2+whale.2`；`AppScope` → 1.1.9/1010009。
- **产物**：core zip 152,790,798 B / 57,885 条目 / sha `80ee08c1…`（与旧容器逐条目只差 3 项：该 client.js +18 B、package.json、dshm-core.json）；
  本机验证件 `whale-verify-1.1.9-vc1010001.hap` 440,166,234 B sha `9d4c2770…`（已 `install -r`）；
  未签名发布件 437,791,078 B sha `b0dbe0bd…`（124 条目全 STORED、无签名条目）。
- **门禁**：补丁 **163/0**（加语义判据后 **166/0**）；resfile-core-zip / entrypoints / resfile-sync / office2pdf-wiring / rg-selfsigned / exec-fix 全过。
- **门禁配套修复**：`--self-test` 的 M10 既有红（rc.2 压缩后 DEDUP 4 条上游原文判据失效，非本次引入）已修 ——
  `DEDUP_UPSTREAM_RESTORED` 改**双形态**（源码 + 压缩各一），审计不再跳过；M10/复核改用 `mutateDedupRestored()`
  （改不到任何形态即抛错）。读数：审计 **166/0**、`--self-test` **155 用例 / 0 不合格（PASS）**。
- **发布**：v1.1.9 已发 GitHub + AtomGit（`whale-unsigned.hap` 437,791,078 B sha `b0dbe0bd…`；原子件 size/digest 已核对）。
- **真机验证（2026-11-14 15:30，用户重启 WhaleX 后）✅**：设备树切到 `0.2.2-rc.2+whale.2`；
  宿主日志出现修复后的完整链路 —— `/api/officeKit/generation`→200、**`/api/officeKit/render`→200（248 ms / 11,771 ms）**、
  `/api/workspaceFiles/{readBytes,stat}`→200；`/dshm-office2pdf/convert` 命中数 8→12。用户确认 doc/pptx/xlsx **恢复渲染**。
- 细节：`docs/137`。

## 0.8 2026-11-12：语音功能**搁置**（D-025）

- 用户看过官方 dsh desktop：语音 ≈「语音输入代替打字」，对 WhaleX 收益不大 ⇒ **不接 Speech Kit 改造**，保持现状
  （SenseVoice 优先 + Core Speech Kit 兜底，已随 v1.1.8 发布），不删 230 MB 模型链、不删 17.4 MB onnx/sherpa 原生库。
- 规划留档：`docs/136-语音能力规划（Core Speech Kit）.md`（状态=搁置；日后启用直接按其 M0 能力探测起步）。
- ⇒ 后续发版/冒烟**不再把语音列为待办**；除非用户重新提出。

## 0.7 2026-11-12（v1.1.8）：rg 改为构建期自签名（补 rc.2 的 grep/glob 缺口）

- 背景：rc.2 把 rg 执行迁到 `@deepseek-ai/dsh-util-ripgrep`，旧 34 KB find/grep 降级整段失效（v1.1.7 的已知缺口）。
- 方案：`pack-core` 的 `ensureRipgrepPlatformPackage()` 用 **`ohos-selfsign`** 给 rg 追加 `.codesign`（sign+verify），
  注入到 **`@vscode/ripgrep-openharmony-arm64`**（`@vscode/ripgrep` 按 `process.platform` 拼包名），并清掉旧 `linux-arm64`
  目录；`hostcore/app/main.js` 的 rg 真身路径/PATH wrapper 同步改新包名。
- 实测：HAP 内 core zip 的 rg → `ohos-selfsign verify` codesign/selfsign/signature_match 全 yes，沙箱内直接执行输出
  `ripgrep 15.0.0`（⇒ 端侧 grep/glob 走真 rg）。
- 门禁：新增 `tools/assert-rg-selfsigned.mjs`（13 项）；删除 `tools/assert-fs-search-fallback.mjs`；`assert-exec-fix` 同步。
- 产物：core zip 145.7 MB / 57,885 条目 sha `4c6f2118…`；HAP 1.1.8/1010008 未签名件 **437,791,076 B** sha `0c224286…`。
- **真机验证（2026-11-12）**：rc.2 树上 `glob`/`grep` 正负向全通（20 文件 / 31 命中 / 无匹配不报错），
  设备内 `@vscode/ripgrep-openharmony-arm64/bin/rg --version` → `ripgrep 15.0.0` ⇒ 缺口已修复。
- 前置：构建机需有 `ohos-selfsign`（缺失 pack-core 直接 die）。

## 0.6 最近一次（2026-11-12）：核心升级 `0.2.2-rc.1+whale.1` → `0.2.2-rc.2+whale.1`

- 上游 rc.2：包 330→336（+14/−8，含 agent-team 转正、cua 回归、office-kit、mcp-manager、util-ripgrep）；
  **76/333 包的 lib js 变成压缩产物**（本次补丁返工根因）；原生依赖范围不变；cordis 未变。
- 协议 150→158（+13/−5，零形状变化）；**Office 服务重构**：`officeToPdf` → `officeKit`
  （render 参数 workspaceFileScopeId/path/priority，返回 RenderedDocumentBytes）⇒ `dshm-office2pdf` 服务键改
  `officeKit`、profile 停用项改 `office-kit`、office 门禁已改；`Endpoints.ets` 重生成、矩阵加 rc.2、漂移门禁 0。
- 补丁：删 fs-local 权限文案（上游自带 `fsErrorFromErrno`）；装甲×3/PDF/侧栏页签/语音×2 全部改**双形态**（兼容压缩产物），
  rc.2 上全部命中；`check-core-openharmony-patches` **161/0**（判据同步兼容压缩产物、删掉已撤除的那条）。
- 体积：新增 prune `libreoffice-kit-wasm/assets`（-121.9 MB 原始）+ `libreoffice-kit/frame-forwarding/prebuilds`；
  core zip **152,793,400 B / 57,886 条目** sha `0ae67489…`；HAP **437,793,662 B** sha `81d49a4a…`（1.1.7/1010007）。
- 门禁：entrypoints 679/4,352 PASS、PTC×2、native-closure、web-fetch-jitless、parity、cli-shim 40/40、fetch-shim、
  resfile-sync 19、resfile-core-zip ✅、office2pdf-wiring 22/22、hdc-bridge-embed ✅、compat-drift 0。
- **已知缺口**：`fs-search` 降级未移植（上游把 rg 执行迁到 `dsh-util-ripgrep`）⇒ 端侧 `grep`/`glob` 工具暂报 SEARCH_FAILED；
  待选：重写降级 或 构建期用 `ohos-selfsign` 给 rg 自签名。
- **待办**：真机冒烟（启动/Office/语音/插件页/UI 自动化/grep 缺口）；出 GitHub+AtomGit release（v1.1.7）。

## 0.5 最近一次（2026-11-05）：核心升级 `0.2.2-alpha.2+whale.3` → `0.2.2-rc.1+whale.1`（已装机）

- **换核**：上游 `@deepseek-ai/dsh` 0.2.2-rc.1。协议端点 147→150（+5/−2 全在 schedule 域；
  `schedule/{catalog,list,history}` 与 `session/observeProjections` 有形状变化；Whale 不调用 schedule ⇒ 零调用代码改动）。
  包 +4/−3（新增 `dsh-fs-patch`/两个 client-ui 包/`rrule`；移除 cua 系，仓库零引用）；
  cordis 4.0.6-alpha.2→4.1.0（导出集与实现相同）；原生依赖范围不变（sharp/koffi/node-pty 同 alpha.2 ⇒ overrides 沿用）；Node >=24.9.0 满足。
- **改的两处工具**：
  1) `tools/pack-core.mjs` `patchFsLocalLink()` 改**双形状**（上游把 `createIfAbsent` 形参改成 `options` 对象；
     新形状 `options.createIfAbsent`/`displayPath`，旧形状保留，都不中才 die）；
  2) `tools/protocol-contract.mjs` 补 **npm 构建描术符表兜底提取**（上游把 typert 描述符改成构建期序列化表，
     旧正则 0 命中 ⇒ 以前跑 compat-drift 是假绿；现已可提取 150/150，`docs/128` 那条 BLOCKED 的根因即此）。
- **协议基线**：`Endpoints.ets` 重生成（150 端点 / 流式 16）；`CompatIndex.SUPPORTED_VERSIONS` 加 `0.2.2-rc.1`
  并补记矩阵历史；漂移门禁 **exit 0**，负测试（alpha.2 契约）**exit 1**。
- **产物**：core zip `dsh-core-0.2.2-rc.1+whale.1-openharmony-arm64.zip` 108,464,120 B / 44,879 条目 /
  sha256 `c2cb6aeb0bd1a140…`（resfile 已 place 且三处一致）；HAP `whale-dev-core-022rc1.hap`
  395,816,448 B / sha256 `67f7e2f0fb759640…`（1.1.5 / 1010001），**已 `hdc install -r` 覆盖安装成功**。
- **门禁全绿**：补丁 173/0、入口 PASS（663/3,990）、PTC PASS×2、native-closure PASS、web-fetch-jitless PASS、
  parity PASS、cli-shim 40/40、fetch-shim 全过、resfile-sync 19 件、resfile-core-zip ✅、签名 47/1（koffi，与 alpha.2 同 ⇒ 非回归）。
- **待办**：用户冷启动冒烟（清单见 `docs/134` §5）；冒烟通过后可清旧树 `cores/0.2.2-alpha.2+whale.3`（≈674 MB）；
  git 提交本轮改动（pack-core/protocol-contract/Endpoints/CompatIndex/docs/134/README/HANDOFF）。

## 0. 最近一次（2026-11-04）：UI 自动化卡死 → 两处根因已修（hdcb v5）

- ① **启动期 detached spawn 破坏宿主子进程回收**：会话里任何命令永不返回、8s 超时不回、终止无效；
  证据是子进程 `Z` 僵尸 + 宿主 180s 后才"杀"它。已改为启动期不 spawn（只同步文件），修复延迟到首次用 hdc。
- ② **hdcb 端口发现把 90s 耗尽**：无线调试端口每次开机/换网都变，旧逻辑进入全端口扫描。
  v5 改成"`persist.hdc.port` 每次现读 + 一次 tconn；读不到才做一次 ~3s 有界扫描；仍失败 exit 3"，
  不重启 server、不循环自愈。插件 fast 通道失败时先用缓存端口做一次 ≤2.5s tconn。
- 源码：`Common/dsh-hdc-bridge/bridge.sh`（模板 v5）、`hostcore/app/hdc-bridge-assets.js`（embed 重生成）、
  `hostcore/plugins/dshm-screen-pilot/lib/hdc.js`、`hostcore/app/dshm-hdc-bridge.js`（boot 不再 spawn）。
- 设备：`$HOME/bin/hdcb`（v5）+ `port.cache` 已部署；WhaleX 里 `screen_size` 已验证可用。
- 未做：正式包（只影响"以后新装/别人装默认生效"）；旧 `hdc -m` 残留清理。
- 细节：`docs/133` §九。

## 0. 最近一次（2026-11-03）：链接外开兜底收窄（两处）

- ① 聊天里点链接：侧栏已打开、还弹「打开外部浏览器？」——上游锚点 onClick 自己
  `preventDefault()` 后开侧栏，壳垫片又在**捕获阶段**投一次 `confirm`。修法：监听改**冒泡** +
  `if (ev.defaultPrevented) return` + confirm 1.5s 同 URL 去重。
- ② 侧栏浏览器（应用自己开的 iframe）里点「弹新窗」的链接（B 站视频）：端侧
  `multiWindowAccess=false` 弹不出真窗，旧逻辑掉到 confirm。修法：子框架内
  `window.open` / `_blank` 改为**当前侧栏 tab 内自跳转**（`inSubframe` + `navigateHere`）。
  顶栏行为不变；「侧栏再开新 tab」需要新增 client 插件（动核心树），本次不做。
- ③ ②的第一版把 B 站页面变成**无限刷新**（每 ~250ms 一轮、同一 URL、地址栏不动）：站点防 iframe
  脚本在文档早期 `window.open(location.href)`，自跳转 = 新文档 + 新垫片 ⇒ 自我循环（跨文档后
  800ms 去重无效）。修法：`navigateHere` 加**两道闸** —— 同址（origin+path+search）不跳；
  必须有 **1.5s 内真实点击手势**（捕获阶段记 `isTrusted`，早于站点 onClick）。
- 验证：垫片行为断言 顶栏 5 项 / 子框架 9 项（含无手势、同址两类循环场景）全 PASS，
  旧代码负控 3 项 FAIL；最终 HAP **396,448,917 B** sha256 `d8c4583f…`，`ets/modules.abc` 内
  `normalizeUrl` / `subframe skip no-gesture` / `subframe skip same-url` / `isTrusted` 各 1 处；
  已 `hdc install -r` 覆盖安装（同签名同 versionCode 1010000，el2 数据未动），token/Profile 正常。
- 坑：`OPEN_LINK_SHIM_JS` 是 TS 模板串，垫片内注释出现反引号会提前终止模板串（ArkTS 报
  `',' expected` 且行号落在几十行之后）。改这个垫片时注释里禁反引号。
- 文档：`docs/131`。
- **待用户冒烟**：重启 WhaleX → ①聊天里点链接（设置=侧边栏）应只在侧栏打开、不弹框；
  ②侧栏浏览器里点 B 站视频应**只跳一次**到视频页、不弹框、不循环刷新；③设置改成「新标签页」
  后点聊天链接应弹一次确认框。
- 读新 Whale 端侧日志（本机可用）：`hdc shell "tail -c 20000 /data/app/el2/100/base/com.jwhsoft.whale/haps/entry/files/diag-web-console"`
  —— 垫片的 `[dshm-link] …` 行都在这里（旧 Whale 的在 `/data/storage/el2/base/haps/entry/files/`，本会话读不到）。


## 0.1 发行（v1.1.1，2026-11-03）

- 版本：`versionName 1.1.1` / `versionCode 1010001`（`AppScope/app.json5`）；核心树未变（`0.2.2-alpha.2+whale.2`）。
- 发行物：**未签名** `whale-unsigned.hap` · **394,071,930 B** · sha256 `c1ffeaa32436e04fb7ac09846c2e147d831e946068ad327354e5d275daec976a`
  （源文件 `dist/release/whale-unsigned.hap`；同目录 `whale-signed-1.1.1.hap` 396,448,917 B 是开发签名版，**不入发行**）。
- 两个平台的 tag/发行都已发：GitHub <https://github.com/fufay/whale/releases/tag/v1.1.1>（release id 432810453，asset id 705913262）、
  AtomGit <https://atomgit.com/Kevin911/whale/releases/tag/v1.1.1>；README 下载表已指向 v1.1.1。
- 核验：GitHub asset digest = `sha256:c1ffeaa3…`；AtomGit 资产按 URL 重新下载一遍，大小/sha256 与本地逐字节一致。
- **本机装机坑（2026-11-03 实测）**：`versionCode` 从 1010000 升到 1010001 后再 `hdc install -r` 会失败：
  `install failed due to grant request permissions failed. PermissionName: ohos.permission.ACCESS_USER_FULL_DISK`
  —— **同 versionCode 的覆盖安装能过**（对照实验：重装 d8c4583f 的 1.1.0 立即成功），
  说明升级路径会拿 Profile 的 ACL 校验受限权限，而本机默认用 365 天**无 ACL** Profile。
  现状：设备上仍是 1.1.0（代码与发行包一致，仅版本号字段不同）。
  **决定（用户 2026-11-03）**：**下次更新新功能时**按「方案 2」处理 —— 删掉
  `entry/src/main/module.json5` 里的 `ohos.permission.ACCESS_USER_FULL_DISK` 声明
  （步骤/验收/回退见 `docs/125` §九、决策 `DECISIONS.md` D-023）；在那之前不要为纯热修去动权限面。
- 未签名包的产法（删签名块 + 全 STORED 重打包，与 `tools/build-dev-hap.sh` 第 2 步同款）：
  `python3 -  whale-signed-1.1.1.hap whale-unsigned.hap` + 跳过 `META-INF` / `*signature*` 条目。

---


## 0.2 最近一次（2026-11-04）：screen-pilot 性能版并入核心树

- 来源：`Common/dsh-screen-pilot/`（源码唯一真源，HANDOFF §3 交接）→ 7 个 `lib/*.js` 逐字节覆盖到
  `hostcore/plugins/dshm-screen-pilot/lib/`（包名保持 `@deepseek-ai/dshm-screen-pilot`）。
- `coreVersion`：`0.2.2-alpha.2+whale.2` → **`+whale.3`**；`pack-core --skip-install --place-in-app`
  产出核心 zip **109,170,367 B** sha256 `404d478e…`（46,269 条目，与 +whale.2 相同）；
  与 +whale.2 产物**逐项 diff 只有 7 个文件**（6 个插件 lib + package-lock）。
- **依赖树零漂移**：裸 `npm install` 会拉到 31 个更新的上游预发布版（含 `@deepseek-ai/cordis`），
  正确做法是复制 +whale.2 的 `package-lock.json`（只改根依赖版本串）后 `npm ci` —— 636 包版本差异 0。
- HAP：正式号 **1.1.2 / 1010002**（396,457,103 B sha `61bac660…`）；本机自测用
  `WHALE_DEV_VERSIONCODE=1010000` 覆盖出包（396,457,107 B sha `27844877…`）并已覆盖安装成功。
- 本机装机口径变化：调试 Profile 无 ACL ⇒ **versionCode 升级安装必被权限校验挡住**（试过删
  `ACCESS_USER_FULL_DISK`，下一个报 `ALLOW_EXTERNAL_NATIVE_CODE`，删不得）⇒ 自测一律同 versionCode
  覆盖；对外发版需正式签名（见 `docs/125` §9.4、DECISIONS D-023 的 11-04 更正）。
- 文档：`docs/132`（性能优化 + 出包/核验 + 「为什么包名是 dshm-」的机制说明）。
- **待用户冒烟**：重启 WhaleX（会自动解包 `dshm/cores/0.2.2-alpha.2+whale.3`，1–3 分钟）后，
  让 agent 调一次 `ui_dump` / `screen_capture` / `ui_tap_text`，确认截图内容正确、点击落点正确
  （点击是真实操作，需用户在场）。


## 0.3 最近一次（2026-11-04 下午）：hdc 桥 v3 + 随包部署（修「UI 自动化把应用冻死」）

- 现象：新 Whale 里调任意 `ui_*`/`screen_*` 工具，整个应用卡死，Host 随后新 boot pid 重启；不调就稳。
- 根因（`docs/133` 有完整取证）：重装 HAP 时系统杀掉桥子进程 + `$HOME/tmp` 被清 ⇒ 桥 socket 丢；
  已部署 hdcb 里 `@BRIDGE_DIR@` 是旧源码路径（目录已搬走）⇒ 自愈必失败；hdcb 失败后仍盲 exec 真
  hdc ⇒ 卡握手；旧版 screen-pilot `execFileSync` 同步调用 ⇒ Host 事件循环冻死 ≈78s，被系统杀进程。
- 修复：`Common/dsh-hdc-bridge/bridge.sh` 升 v3（运行时解析桥目录 / repair 加锁 / **修完必须验证
  否则 exit 3** / 探测套 timeout / 编译失败不拆桥 / repair.log / fakecred 路径从 `$HOME` 推导）；
  桥脚本**随 HAP 分发**（`hostcore/app/dshm-hdc-bridge.js` + `tools/embed-hdc-bridge.mjs` 内嵌、
  启动同步到 `$HOME/.hdc-bridge/src` 并后台重建，`tools/check-hdc-bridge-embed.mjs` 门禁带负控）；
  `hostcore/app/dshm-user-rows.js` 新增 `purgeShadowSeedPackages`（清 profile 里 `@deepseek-ai/dshm-*`
  旧副本，否则核心树新版插件永远不生效）。
- `tools/lib/host-app-files.mjs`：Host 入口清单抽成唯一真源（原来两处各抄一份）。
- 版本 **1.1.3 / 1010003**；发行候选 HAP `dist/release/whale-signed-1.1.3.hap` 396,494,163 B
  sha `c2e8739a…`；本机同版本号覆盖版 `dist/signing/dev-profile/whale-dev-local-bridge.hap`
  396,494,167 B sha `c7473b14…`，已 `hdc install -r` 成功（核心树仍是 `+whale.3` 未变）。
- **待用户重启应用后验证**：`$HOME/.hdc-bridge/src/bridge.sh` 出现、`repair.log` 里 `repair done rc=0`、
  `$HOME/tmp/hdcshim_hdc_server` 在、`bin/hdcb` 里是 `hdcb-v3-20261104`、Host 日志有
  `[插件卫生] 清理…影子副本`；再让 agent 调一次 `ui_dump`/`screen_capture`：不卡死、工具数 11。

## 1. 当前目标

- 当前阶段：**Node 升级 Phase 0 已完成**（v24.21.0 已接进 Whale，HAP 已出、**待用户装机冒烟 + 冷启动验证**，见 `docs/124`）。
- 下一阶段：alpha.2（0.2.2-alpha.2）纳入（Phase 1 物化/审计 → 2 patch 适配 → 3 插件/profile → 4 打包门禁 → 5 真机）。
- 收尾文档：`docs/122`（A1–A3 + B1–B2 的设计/验证/已知边界/回退）。

## 2. 上次做到哪（2026-10-24）

- 本轮提交：
  - `7862abb` A1：`removeRowBlocks` 整块删除纯函数 + 零网络门禁 `check-dshm-uninstall.cjs`
  - `0ca890f` A2：`removeSpecInner` 接线（备份/原子写/写后严格解析/失败回滚 `ok:false`、市场行清理、`coreDir`）
  - `33177b2` A3：`package.json` 写盘加固（原子写、写前校验、坏文件 `.bak-invalid-*` 留档）
  - `71a3a77` B1：`dshm-profile-check.js`（`verifyAndRepair` L0/L1/L2/L3）+ 门禁 `check-dshm-boot-check.cjs`
  - `747a629` B2：接进 `ensureProfile()`（`fatal` 才 `fail()`、异常降级不阻断、boot 期关 `depDiagnostics`）
- 同日更早（10-23 收尾）：`70017ba` 依赖冲突嵌套 + `depWarnings`（`docs/121`）；`524030d`/`02d6c0c` D-008 决策与 `agc-cli` 定位
- 验证读数（本机、离线）：
  - `check-dshm-uninstall.cjs` **47 断言全过**（16 边界 / 3 历史 fixture 前态重建 / `removeSpec` 集成 / 回滚 / 旧代码负测试 / package.json 加固）
  - `check-dshm-boot-check.cjs` **33 断言全过**（L0 零写入 / L1 四类坏输入 / L2 safe-mode / 种子坏 fatal / 负测试 / §7 接线静态断言）
  - `assert-resfile-sync` 16 件同步；10-23 依赖冲突回归 11/11；`check-resfile-core-zip`/`assert-core-entrypoints`/`assert-cli-shim` 通过
- **装机冒烟（2026-10-24 14:24，已通过）**：修正版 HAP `584267f2…` 已装（设备侧
  `dshm-profile-check.js` 与源码逐字节一致）；最近一次 boot 日志只有
  `启动检查：诊断 2 条（不影响启动）`（`entry id 重复`，属合法覆盖语义），**无 `repaired`**；
  `profile-guard --check` 绿；6 条设置 carried 条目均在。装机回归（B 把核心树设置条目
  误判为坏条目 → 每次启动回设置向导）的修复与门禁 §3b2 见 `docs/122` §四之二；丢失设置已从
  `.profile-guard` 备份恢复。
- **未验证/未做**：
  - 小尾巴（非阻塞）：`clean` 启动不写 `.dshm-boot-check.json`，旧的非 clean 记录会残留；
    本次已手工清掉，代码侧"clean 时删除陈旧 boot-check"留作下一批。
  - `check-dshm-installer.cjs` 的 GitHub 集成段在本机沙箱会卡在 codeload 下载（环境网络），建议代理环境重跑一次。

### 2026-10-27：JIT 实验已回退（D-010），默认恢复 jitless + 保留 ACL 自证探针

- **结论**：debug 签名包在"安装后、系统重启前"可短暂启用 JIT（`jitless=false`、WASM 可用、
  ACL 探针 `granted=false`、进程有 ~12MB `rwxp` 脏页）；但**系统重启后 ArkTS 能起、Host/libnode
  在 V8 初始化阶段崩溃**（无 `runProfile`/无页面加载，白屏闪崩）；同签名 jitless 包正常。
  ⇒ 调试域的 JIT 放行只是安装/调试会话的临时态，重启即失效；ACL/调试 Profile 流程是必要的。
- **代码已回退**：`RuntimePort.buildHostArgv` 恒带 `--jitless`；`NodeRuntime` 恢复；
  `tools/check-store-readiness.mjs` 恢复"必须保留 --jitless"断言（`RESULT: PASS`）。
- **保留**：ACL 自证探针（`entry/.../AclProbe.ets` → `acl-jit-probe.json` →
  `host-ready.json.runtime.aclJitExecMem`）；`hostcore/app/main.js` 的读取逻辑。
- **产物**：`whale-rc.2-jitless-aclprobe-signed.hap`（336,917,827 B / sha256 `d96d586c…`）
  ——默认 jitless + 探针；JIT 实验包已归档（勿日常使用）。
- **文档**：`docs/123`（实验复盘，已改名）、`DECISIONS` D-010、`docs/50` §4.4、README、本文件。

### 2026-10-28：Node 升级 Phase 0（v24.21.0）已接入，待装机冒烟

- 产物来自 `Common/node-ohos-build`（本机原生构建）：`libnode.so.137.stripped-resigned` 121,510,116 B / sha256 `6e66171b…`；
- 已替换 `entry/libs/arm64-v8a/libnode.so.137`（旧版备份 `dist/rollback/libnode.so.137.node24.2.0`，sha256 `09984895…`）；
- 头文件用 **brew 真 bash** 同步到 `entry/src/main/cpp/node-headers`（24.21.0），**清 native 缓存**后重编 `libdshhost.so`；
- 新 HAP：`331,506,058 B` / sha256 `bb4cb106…`；HAP 内 libnode 121,501,784 B（打包去 `.codesign`），dynsym/`node::Start`/`--jitless`/版本串核验通过；核心树未动；
- 门禁：store-readiness PASS、resfile-sync 16 件、core-zip 通过、dshm 46/35 全过；
- **未装机**；待用户 `hdc install -r` 后看 `host-ready.json.runtime.nodeVersion=v24.21.0`、`jitless=true`、natives ok，并**系统重启一次**。
- 文档：`docs/124`、D-011、README/docs-50 同步。

### 2026-10-28：调试双包 `com.jwhsoft.whale` + 本地调试签名

- 为了在不影响日常包 `whale.jwh.chat` 的前提下调试 Node 24.21/alpha.2，已把工程包名改为
  **`com.jwhsoft.whale`**（`AppScope/app.json5`、`build-profile.json5`、托盘 Want、相关门禁脚本同步）。
- 旧调试 Profile 绑定旧包名，hvigor SignHap 直接拒绝；已通过 AGC 建**调试**应用+Profile（无审核）：
  appId `<AGC_APP_ID>`、Profile `whale-dev-debug`（绑本机设备）、复用调试证书 `whale`。
- 构建产物是 unsigned HAP（hvigor 在 SignHap 停下属预期），用 `tools/sign-dev-hap.sh` 本地签：
  **`whale-dev-node2421-signed.hap`**（331,508,729 B / sha256 `bd598d12…`，包名 `com.jwhsoft.whale`，内含 Node 24.21）。
- 新增 `docs/125`（流程/材料/回滚）；旧包与数据未动。**未自动装机**（等用户手动 `hdc install -r`）。
- hdc bridge 已恢复可用（`hdcb` 直连成功），可用于抓新包 hilog。

### 2026-10-28（晚）：调试双包跑通，Node v24.21.0 在真机验证通过

- 新包 `com.jwhsoft.whale`（与日常包并存）已用 **带 ACL 的调试 Profile**（`whale-dev-debug-full`）装成**全功能调试包**；
- 端口：日常包 3121、调试包 **3122**（`NodeRuntime.hostPort()` 按包名分流）；
- 用户真机实测通过（21:00）：登录、工作区、对话、**终端执行命令**、`Download/com.jwhsoft.whale` 读写；
- Host 读数：`BOOT_00 node=v24.21.0 / jitless=true`、`LISTEN 127.0.0.1:3122`、无 `uncaughtException`；
- 出包一条龙：`sh tools/build-dev-hap.sh`（构建→去签名→全 STORED 重打包→whale 证书+ACL Profile 重签）；
  坑：HAP 条目必须 STORED（DEFLATE 会丢图标）、自动签名 Profile 空 ACL、首次启动慢（~1–2 分钟）；
- ~~日常包 `whale.jwh.chat` 保持不动（Node 24.2.0）~~ → **2026-10-29 起：旧包仅存档、不再更新**；
  主包为 `com.jwhsoft.whale`（显示名 **WhaleX**），`main` 已快进到 alpha.2。

### 2026-10-28（晚）：alpha.2 Phase 1 完成（物化 + 静态审计，0 补丁冲突）

- 分支 `alpha2-phase1`；`coreVersion` → **`0.2.2-alpha.2+whale.1`**（未合并 main）；
- 物化树 `dist/core/work/dsh-core-0.2.2-alpha.2+whale.1`：355.8 MB / 40,718 文件；分发包 `dist/core/dsh-core-0.2.2-alpha.2+whale.1-openharmony-arm64.zip` 103.7 MB / 46,272 条目 / sha256 `0cf5f5f6…`；
- **补丁 0 冲突**：pack-core 32 步全过；`check-core-openharmony-patches` **173/173**；`assert-core-entrypoints` PASS（配方 keepGlobs 补 `**/bowser/README.md`）；
- 包集合：新增 26 / 移除 11 / 版本变化 301；新增包无原生依赖；profile 29 id 全可解析，上游移除 id Whale 未引用；
- 本机 workflow 坑：pack-core 的 npm spawn 失败 ⇒ 手工 `node npm-cli.js install --registry=npmmirror`，再 `--skip-install`；selfSign 仍跳过（同 rc.2 基线）；
- 文档：`docs/126`。**未 place-in-app、未装设备、日常包未动**。

### 2026-10-28（深夜）：alpha.2 官方可选 bundle 对齐（Phase 3 续）

- 按"跟上官方"原则启用 9 个官方 optional bundle：session-search / ralph / badge-skill / session-titles /
  cot-translation / auto-review / tool-worktree / liveshare / forge-bundle；新 UI bundle
  `dsh-personalized-recommendations` + `client-ui-stats` 单行；
- 真机验证：client 插件清单含 action-cards/creation-recommendations/plugin-recommendations/agent-team/
  plugin-market/stats/cot-translation/liveshare/forge，全部 200；页/API 200；
- 暂缓冲突项：voice-input（用户跳过，id 重叠）、terminal-bundle、plugin-market-bundle、agent-team-profile、
  inspector-profile、cua（darwin）、subagent-codex/claude-code —— 清单见 `docs/127`，逐个决策；
- 调试包：`whale-dev-latest-signed.hap` sha `e65ae8ac…`；profile 合并自动生效，无需清数据；
- 文档：`docs/127`；分支 `alpha2-phase1`。

### 2026-10-28（深夜）：alpha.2 Phase 4 完成（门禁+产物核验）

- 全量门禁：**34 PASS / 1 BLOCKED / 1 SKIP**；修了 2 个陈旧门禁（`check-profile-pnpm-bridge` H5 字面锚点→正则语义、`docs/90` 行号引用）；
- BLOCKED：`compat-drift` —— `tools/protocol-contract.mjs` 对 alpha.2 生成 0 endpoint（生成器未适配），不影响运行，列后续；
- HAP：341,046,818 B / sha `7799096435…`；HAP 内 core zip = resfile（`d0068f24…`）；libnode 121,501,784（打包去 codesign）；设备安装成功；
- 体积：rc.2 331.5 MB → alpha.2 341.0 MB（+2.9%，与 core zip +9 MB 一致）；
- 文档：`docs/128`；分支 `alpha2-phase1`。

### 2026-10-28（深夜）：新 Whale 数据迁移恢复（沙箱层已完成，待用户 ZIP）

- 新增 `hostcore/app/dshm-restore.js`（迁移期一次性恢复引导，dev 包 + 完成标记门控），main.js `ensureProfile()` 后调用（BOOT_25）；
- 真机（新 Whale）执行：**1219 ms** 恢复 `bin/agc` 等 3 脚本、`.config` 10 文件、`state` 413 文件（skills/vault/插件数据）、
  attachments **725 文件 / 138.7 MB**、`AGENTS.md` 11617 B、凭据 540 B；BOOT_25_RESTORE_DONE，页/API 200；
- 不恢复：旧 `profiles/**`、`storages/workspace.json`、`install-queue/**`、`host-ready.json`、`home-bin`（原因见 `docs/129`）；
- 旧 Whale 不受影响（旧 HAP 无此模块；只对 `com.jwhsoft.whale` 生效）；
- **用户下一步**：在新 Whale 的 dsh-config-manager 恢复 `Backup/whale-backup/2026-10-28/dsh-config-2026-10-28-7b2b1e.zip` → 重启；
- 文档：`docs/129`。

### 2026-10-28（深夜，续）：config-manager ZIP 恢复失败修复

- 现象：新 Whale 恢复 234 MB 备份 ZIP 报「ZIP 压缩数据总量超过上限」（进度 11%）；
- 根因：`dsh-config-manager` 的 `DEFAULT_ZIP_SAFETY_LIMITS.maxCompressedBytes = 200 MiB`，
  而备份包压缩总量 223.1 MiB；其它上限都够（uncompressed 228.2 MiB / 单条 25.2 MiB）；
- 修复：`dshm-restore.js` 增加幂等 `maybePatchConfigManagerZipLimit()`，启动时把已装插件的
  `lib/utils/zip.js` 上限改为 512 MiB；真机日志已见 `已放宽 ... 200 MiB → 512 MiB`；
- 最新调试 HAP `ae02cc91…`；用户下一步重试 manager 恢复；
- 注意：clean 构建（删 `entry/build`）才能确保 resfile 新文件进 HAP——此前增量构建出现过 HAP 里 main.js 未更新。

### 2026-10-28（深夜，续2）：迁移备份策略调整（用户决定）

- 决定：**后续迁移不备份 sessions**；dsh-config-manager 导出不勾 sessions（ZIP ~8 MB），新包从新会话开始；
- 旧会话留在旧 Whale 沙箱（不卸载旧包即可保留）；本次 223 MB ZIP 仍按已放宽上限恢复；
- 附件是否随迁按下一次需要单独决定；`dshm-restore` 照旧负责沙箱层；
- 决策 `D-019`，细节 `docs/129 §七`。

### 2026-10-29（凌晨）：本次迁移不恢复附件（用户决定）

- `dshm-restore` 新增 `dropMigrationAttachmentsOnce()`：新包启动一次性删除已恢复的旧附件（138.7 MB），
  写 `$DSH_HOME/.dshm-restore-attachments-dropped` 防误删以后新会话附件；旧 Whale/备份 tar 保留原件；
- 真机日志已见 `已删除本次迁移恢复的旧附件`；HAP `99d0b991…`；
- 下一步：旧 Whale 重新导出**不含 sessions** 的 ZIP（~8 MB）→ 新 Whale 导入；附件不用管。

### 2026-10-29（00:16）：迁移收口（数据层已落盘，其余明日验证）

**已完成**
- alpha.2 Phase 1–4（门禁 34 PASS / 1 BLOCKED compat-drift / 1 SKIP；HAP `99d0b991…`，core zip `d0068f24…`）；
- 新 Whale 数据迁移：Host 一次性恢复沙箱层（vault/skills/AGENTS/bin/.config；附件按决定删除）；
- dsh-config-manager ZIP 上限补丁（200→512 MiB）+ 小 ZIP（7.8 MB，不含 sessions）导入成功；
- 迁移冲突选择口径、旧插件待重装清单：`docs/129 §九`，清单在
  `Backup/whale-backup/2026-10-28/插件清单-待新包装回.txt`。

**明日验证（用户）**
1. 模型对话/凭据；2. 工作区指到 `DSH_Proj`；3. 按清单重装 7 个旧插件（装卸前跑 profile-guard）；
4. AGENTS/skills/插件页/Agent Teams；5. 重启一次确认导入后稳定。

**之后（Phase 5/6）**
- Phase 5：长会话/多子代理/多插件稳定性，token/缓存观察；
- Phase 6：`alpha2-phase1` → `main` 合并、文档/HANDOFF/DECISIONS 收尾、旧插件回归、
  决定 `com.jwhsoft.whale` 作为主包与旧包数据保留策略；`dshm-restore` 迁移引导可择机移除。

### 2026-10-29（10:35）：调试包显示名改为 WhaleX（包名不变）

- 应用列表/任务卡/托盘显示名：新 Whale（`com.jwhsoft.whale`）→ **WhaleX**；日常包仍 Whale；
- 改动：`AppScope` 的 `app_name` + `entry` 的 `module_desc`/`EntryAbility_desc`/`EntryAbility_label`/`BackgroundAbility_label`/`tray_hover_tips`；
- clean 构建后 HAP `e9185506…`，已 `hdc install -r` 覆盖安装（数据未动）；
- 文档：`docs/125` 一·补。

### 2026-10-29（11:10）：主线收拢为单一主包 WhaleX（Phase 6 收尾第一步）

- `main` **快进合并** `alpha2-phase1`（`d093207`，无冲突；两分支现等价）；
- 旧包相关脚本改到新包名：`tools/device-acceptance.ps1`、`device-code-fingerprint.ps1`、
  `update-device.ps1`（共 6 处 `whale.jwh.chat` → `com.jwhsoft.whale`）；
- `tools/dshtest.py`：`APP` 改为 `com.jwhsoft.whale`，支持 `DSHM_APP` 覆盖；
- 门禁注释口径更新：`check-store-readiness.mjs`（`BUNDLE_NAME` 本就是新包名）、`check-workspace-claim.mjs`；
- `README.md`：核心版本 → `0.2.2-alpha.2+whale.1`、主包 `com.jwhsoft.whale`（WhaleX）、Node v24.21.0、
  旧包"仅存档不再更新"；
- **旧包 Whale（设备已装）不受影响**，仍可用；只是不再作为发版目标。

### 2026-10-29（晚）：Office 预览与官方对齐 —— 走 HAP 内置 office2pdf ✅

- **做法**：不认领后缀、不自己渲染；**顶替上游 `officeToPdf` 服务**（同名 service）⇒ 官方
  `OfficeBody` + 官方 PDF 渲染器全复用，转换走 HAP 内置引擎（Rust/Typst 经 CMake NAPI 外壳 dlopen）。
- **必须同时成立的 6 个接点**（错一个就静默退化，已全部收进门禁）：
  ① profile 停用上游 `office-to-pdf`；② 启用 `dshm-office2pdf`；③ 停用 `dshm-office-system-preview`
  （让出认领）；④ `render()` 参数名逐字 `workspaceFileScope`（Gateway 按参数名查 wire 映射）；
  ⑤ 插件**不导出 apply**（否则 cordis 不实例化服务类）；⑥ 外壳必须 CMake 构建 + `DT_NEEDED libnode`，
  `libs/` 内有 Rust `liboffice2pdf_capi.so`，ArkTS 字体桥就位。
- **字体（行距叠行的真因）**：office2pdf 的替换链只认 `Noto Serif/Sans CJK SC`；`getFontByName`
  查不到它们 ⇒ 字体桥改**直连** `/system/fonts/NotoSerifCJK-Regular.ttc` + `NotoSansCJK-Regular.ttc`
  复制进 `filesDir/office2pdf-fonts/`（OFL，不进 HAP）。
- **门禁**：新增 `tools/check-office2pdf-wiring.mjs`（22 项静态接线判据）；`coreVersion` → `0.2.2-alpha.2+whale.2`。
- **真机**：docx/pptx 正常、中文行距正确、xlsx 走官方前端解析不受影响、pdf 正常；
  HAP 396,445,868 B / sha `ce3f91e2…`；core zip `455eb733…`（109,160,835 B）。
- **未做**：工具栏「用系统打开」按钮 —— 尝试时触发 documentpreview 激活失败（页面起不来），
  **已整块撤回**，备份 `/tmp/o2p-button-wip/`，重做需换不冲突机制并先离线验证（见 `docs/130` §9）。
- 文档：`docs/130`；引擎构建脚本 `tools/office2pdf/build-capi.sh`；C ABI 源码 `tools/office2pdf/capi/`。

### 2026-11-01：仓库公开 + 双平台发布（GitHub / AtomGit）

- 仓库公开：<https://github.com/fufay/whale>（原 private 已置 public，admin 权限已核）；
  AtomGit 镜像：<https://atomgit.com/Kevin911/whale>；
- 已推送 `main`（含合并远端 2 个快照提交：用 `git commit-tree` 造合并提交，绕开本机 `git merge` SIGABRT）；
- **Release `v1.1.0`** 双平台均含未签名 HAP（394,069,274 B，sha256 `f071e7d7…`）：
  GitHub <https://github.com/fufay/whale/releases/tag/v1.1.0> ·
  AtomGit <https://atomgit.com/Kevin911/whale/releases/tag/v1.1.0>
- README 重写为公开版：下载表、安装（hokit）、从源码构建（工具/大件清单/步骤）、
  第三方非 MIT 运行库清单（GPL/LGPL/PSF 等只给上游链接，不随包分发）、Office 预览说明；
  DSHM 来源按用户要求移到文末一句；
- 注意：AtomGit 的 release 附件不是 `attach_files`，而是
  `GET /releases/:tag/upload_url` → 拿 `{url, headers}` → **PUT** 上传（OBS 直传，`success` 即完成）。

### 2026-11-03：调试签名 Profile 过期问题根治（改用 365 天无 ACL Profile）

- 现象：11-03 起 WhaleX 弹「应用已过期，无法继续使用」——**不是 JIT Profile**，是带 4 项 ACL 的调试 Profile
  `whale-dev-debug-full` 于 **2026-11-02 20:54** 到期（AGC 对带 ACL 的调试 Profile 只签 5–7 天）；
- 先续签一次（`whale-dev-full-1103`，到 11-08），随后做 **A/B 实测**：同 HAP 换 Profile，
  `atm dump -t -b com.jwhsoft.whale` 读 token 权限 ⇒ **带 ACL 与无 ACL 完全一致**；
  `ACCESS_USER_FULL_DISK` 在本机系统**无定义**（`atm perm -g` 报 does not exist），两者都是 -1；
- 结论：ACL Profile 无收益 ⇒ 统一改用 **`whale-dev-debug.p7b`（无 ACL，有效期 2027-10-27）**；
  `tools/build-dev-hap.sh` / `tools/sign-dev-hap.sh` 默认 Profile 已切换（可用 `WHALE_DEV_PROFILE` 覆盖）；
- 真机：已用 365 天版重签并装机（HAP `9e3b2ea5…`），启动正常；
- 文档：`docs/125 §八`。

## 3. 下一步（按优先级）

1. **Phase 0 装机冒烟（用户执行）**：装 `whale-node2421-phase0-signed.hap` → 看 `host-ready.json.runtime.nodeVersion=v24.21.0`/`jitless=true`/natives → 会话/工具 → **系统重启一次**；失败用旧 HAP/libnode 回滚。
2. 冒烟通过 ⇒ 启动 **alpha.2 Phase 1**（物化 + 审计，见 `docs/README`/本文件计划）。
3. 上游稳定版（0.2.2）发布后重新评估是否直接跟稳定版。

## 4. 已知坑 / 约束（别重复踩）

- 真机数据/签名物料不可删；一律 `hdc install -r` 覆盖安装。详见 `AGENTS.md` §最高优先级。
- 出包必须 `node tools/pack-core.mjs --place-in-app`；本轮只改 HAP resfile（`hostcore/app/*`），**未动核心树**，故 `coreVersion` 不变。
- 改 `hostcore/app/*` 后必须 `node tools/place-host-app.mjs` + `assert-resfile-sync.mjs`；**新增模块要同时加进 `place-host-app.mjs` 与 `assert-resfile-sync.mjs` 的清单**（漏了 = 端侧 MODULE_NOT_FOUND）。
- `hostcore/app/*` 禁止新增运行时 npm 依赖（严格 YAML 从核心树按绝对路径 require，见 `dshm-yaml-check.js`）。
- 裸跑 `pack-core`/`place-toolchain` 会改树内 `builtAt` 或重 gzip resfile，导致与已出 HAP 失同步（`docs/116` §9）。
- 完整门禁/端侧读数坑：`docs/120`。
- **Node 升级相关（2026-10-28）**：`bash` 是垫片，跑 `tools/node-runtime/*.sh` 要用 brew 真 bash（`/storage/Users/currentUser/.harmonybrew/bin/bash`）；改 `node-headers/` 后 hvigor **不会**自动重编 native，必须删 `entry/build/default/intermediates/cmake` 与 `entry/.cxx` 再 build；HAP 打包会去掉内嵌 .so 的 `.codesign`（dlopen 不需要，属正常）。详见 `docs/124`。

## 5. 本次改动（2026-10-24）

- 新增 `hostcore/app/dshm-yaml-check.js`（严格解析/原子写/备份）、`hostcore/app/dshm-profile-check.js`（B 检查/修复）。
- 改 `hostcore/app/dshm-installer.js`（卸载整块删除 + 写后校验回滚 + 市场行清理 + `package.json` 加固）、`hostcore/app/main.js`（`instOpts.coreDir` + B 接线）。
- 新增门禁 `tools/check-dshm-uninstall.cjs`、`tools/check-dshm-boot-check.cjs`；`place-host-app`/`assert-resfile-sync` 清单扩到 16 件。
- 文档：`docs/122`、`docs/README` 索引、`docs/120` 门禁清单、`DSHM问题汇总与解决/issue-端侧插件卸载写坏profile-overlay导致无法启动.md` 的"已修复"更新。

## 6. 开工/收尾模板

开工：

```text
项目 Common/whale。先读 HANDOFF.md、AGENTS.md、DECISIONS.md，再看 git status / git log --oneline -20。
本次只做：<一个明确任务>。
结束前更新 HANDOFF.md（完成/未完成/坑/下一步/验证命令）。
```

收尾：

```text
收尾：更新 Common/whale/HANDOFF.md：
1) 改了什么（文件/commit）2) 验证结果 3) 没做完的 4) 新发现的坑 5) 下一步。
```
