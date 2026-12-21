/**
 * 兼容面解析逻辑：由端点上表 + 探测表推导「某能力是否可用」与「参数怎么构造」。
 *
 * 这是把「上游知识」转化为「产品行为」的**唯一**转换点：
 *   - 入口置灰依据：`evaluateCapability()`
 *   - 参数构造依据：`buildArgs()`
 *   - 版本判定依据：`checkVersion()`
 * UI 与状态层只消费本文件的结果，不直接读 DSH_ENDPOINTS。
 */

import {
  ArgsShape,
  CapabilityState,
  DshCapability,
  DshEndpoint,
  EndpointProbe,
  ProbeTable
} from './CompatTypes';
import { DSH_CAPABILITIES, DSH_ENDPOINTS, UPSTREAM_IDENTITY } from './Endpoints';

/** 版本判定结论 */
export enum VersionVerdict {
  /** 在受支持矩阵内 */
  SUPPORTED = 'supported',
  /** 未验证但可继续（提示用户） */
  UNVERIFIED = 'unverified',
  /** 明确不兼容（缺少协议骨架） */
  INCOMPATIBLE = 'incompatible'
}

/** 版本判定结果 */
export interface VersionCheck {
  verdict: VersionVerdict;
  /** 用户可见说明 */
  message: string;
  /** 建议 */
  advice: string;
}

/**
 * 受支持矩阵（D1 §11.4）。
 *
 * 升级流程：改这里 + 重跑基线工具 + 重跑漂移门禁。
 * 值语义：supported = 已验证；unverified = 允许连接但提示；其余视为不兼容。
 *
 * 记录（D5 升级手册第 3 步）：
 *   0.1.2-rc.1 —— 首个基线（74 端点，2026-09-10 实测）
 *   0.1.5-rc.1 —— 跨 0.1.3 / 0.1.5 两条线后的新基线（84 端点）。
 *                 差异：新增 workspaceFiles/*（7）、fileUploads/upload、goals/get、
 *                 sessionFeedback/record；commands/execute 的 images → submittedAttachments。
 *   0.1.5-rc.2 —— **零协议漂移**（84 端点、参数、流式标记逐条一致；
 *                 调用描述符提取结果与 rc.1 **逐字节相同**，1336 个 `.d.ts` 里只有
 *                 8 个 message-feedback 的文件有差异，与我们消费的面无关）。
 *                 因此这里直接纳入矩阵，不需要任何代码或能力映射改动。
 *                 证据：D2 §8.7.18。
 *   同时保留 0.1.2-rc.1：老 Host 仍可用，缺的端点由能力探测降级为入口置灰。
 *   0.1.7-rc.1 —— 端侧首个自建核心树的基线（125 端点）。
 *                 相对 0.1.5-rc.2（84 端点）：**+58 / −7**，另有若干契约变化：
 *                 · 新增 `account/*`、`job/*`、`pluginManager/*`、`schedule/*`、`speech/*`、
 *                   `terminal/*`、`officeToPdf/*` 等命名空间；
 *                 · **移除** `agentPresets/{copy,deletePreset}`、
 *                   `settings/{canOpen,open}AgentPresetDirectory`、`subagents/list`、
 *                   `workspaceFiles/{readAll,readRelated}`；
 *                 · `agentPresets/{list,read,select}` 的**声明包**从 `dsh-agent-presets`
 *                   迁到 `dsh-agent-preset-registry`（端点名未变，调用不受影响）；
 *                 · `workspaceFiles/changes` 增 `path` 参数；
 *                   `workspaceFiles/readBytes` 的 `range` → `options`。
 *   0.1.7-rc.2 —— 端侧当前基线（135 端点）。相对 rc.1：**+10 / −0**，5 处参数形状变化：
 *                 · 新增 `account/{ackBonusNotified,getUnnotifiedBonuses,hasRunningAccountTasks,watchExpiry}`、
 *                   `schedule/{catalog,delete,history,list,update}`、`session/initializeDefaultModel`；
 *                 · `account/{getBalance,getProfile,signOut}` 增 `client`；
 *                   `account/startSignIn` 的 `locale` → `client`；
 *                   `workspace/initializeDefault` 由 `[request]` 变为**无参**。
 *                 ⇒ 这些端点**我方当前均未调用**（见下"影响面"），故本次升级只需
 *                 重生成上表 + 更新矩阵，不必改调用代码。
 *                 证据：`.research/protocol/drift-rc1-to-rc2.txt`。
 *   0.2.0-rc.1 —— 端侧当前基线（138 端点）。相对 0.1.7-rc.2：**+3 / −0**、零契约变化：
 *                 · 新增 `productAnalytics/{enabled,report,watchPolicy}`（后两者其一为
 *                   一元 NAMED、其一为流式，命名空间整体为新包）。
 *                 · 既有 135 个端点**逐条一致**（形状、参数、流式标记、可取消性均无变化）。
 *                 ⇒ `productAnalytics/*` **我方当前未调用**（无对应能力项、无 UI 入口），
 *                 故本次升级只需重生成上表 + 更新矩阵，**不必改调用代码**。
 *                 证据：`.research/protocol/contracts-0.2.0-rc.1.json`（本地取证，
 *                 `.research/` 已被 `.gitignore` 排除）+ `compat-drift` 实跑 exit=1（3 处新增）。
 *   0.2.0-rc.2（140 端点）。相对 0.2.0-rc.1：**+2 / −0**、零契约变化：
 *                 · 新增 `userQuestions/{answer,attachWait}`（前者一元 NAMED、后者流式可取消，
 *                   命名空间整体为新包）。
 *                 · 既有 138 个端点**逐条一致**（形状、参数、流式标记、可取消性均无变化）。
 *                 ⇒ `userQuestions/*` **我方当前未调用**（无对应能力项、无 UI 入口），
 *                 故本次升级只需重生成上表 + 更新矩阵，**不必改调用代码**。
 *                 证据：`.research/protocol/contracts-0.2.0-rc.2.json`（本地取证，
 *                 `.research/` 已被 `.gitignore` 排除）+ `compat-drift` 实跑 exit=1（2 处新增）。
 *   0.2.1-alpha.1 —— 端侧当前基线（140 端点）。相对 0.2.0-rc.2：**零漂移**——
 *                 · 端点数量不变（140），既有 140 个端点**逐条一致**：形状、参数名、流式标记、
 *                   可取消性、声明包全部相同 ⇒ 上表除版本号与采集时间外**一个字节都没变**。
 *                 · 这是连续第四次「契约层零意外」（0.1.5-rc.2 / 0.2.0-rc.1 / 0.2.0-rc.2 / 本次）。
 *                 ⇒ 本次升级只需重生成上表 + 更新矩阵，**不动任何调用代码与能力映射**。
 *                 证据：`.research/protocol/contracts-0.2.1-alpha.1.json`（本地取证，
 *                 `.research/` 已被 `.gitignore` 排除；`endpointCount: 140`）+
 *                 `DSH_CONTRACTS=<新契约> DSH_VERSION=0.2.1-alpha.1 node tools/compat-drift.mjs`
 *                 实跑 **exit=0「无漂移」**（跨版本比对，未先动默认快照）。
 *   0.2.2-rc.1 —— 端侧当前基线（150 端点，2026-11-05 采集）。
 *                 相对 0.2.1-alpha.1（140）：+16 / −9，另有一批契约变化；关键：
 *                 · 新增 `session/{events,observeEvent,observeProjections,observeState,state,wait}`、
 *                   `pluginManager/{listVersions,readBundleDetail,updateBundle}`、`pluginMarket/*`（4）、
 *                   `terminal/attach`、`toolResults/watch`、`schedule/deleteInactive`；
 *                 · 移除 `speech/*`（6）、`terminal/{follow,resize,write}`；
 *                 · 相对已上机的 0.2.2-alpha.2（147）只差 schedule 域：+5
 *                   （`schedule/{create,deliveryLimits,edit,run,view}`）−2（`schedule/{delete,update}`），
 *                   外加 `schedule/{catalog,list,history}` 与 `session/observeProjections` 的
 *                   **参数/流载荷形状**变化（Whale 自有代码不调用 schedule，仅基线需同步）。
 *                 ⇒ 本次升级只需重生成上表 + 更新矩阵，**不动调用代码与能力映射**。
 *                 证据：`contracts-0.2.2-rc.1.json`（150 端点）+ 漂移门禁 exit=0；
 *                 反向负测试：用 alpha.2 契约跑门禁 exit=1。
 *   0.2.2-rc.2 —— 端侧当前基线（158 端点，2026-11-12 采集）。相对 rc.1：**+13 / −5**，零形状变化：
 *                 · 新增 `account/{getNotifications,getNotificationContent,reportNotificationEvent}`、
 *                   `agentTeams/setEnabled`、`mcpManager/{probe,restart,watch}`、**`officeKit/{generation,render}`**、
 *                   `subagents/interruptByUser`、`terminal/watch`、`web/listProviders`、`workspaceFiles/search`；
 *                 · 移除 `account/{ackBonusNotified,getUnnotifiedBonuses}`、**`officeToPdf/{generation,render}`**、
 *                   `subagents/interruptByParent`；
 *                 · **Office 服务被上游重构**：`dsh-office-to-pdf`/`officeToPdf` →
 *                   `dsh-office-kit`/`officeKit`（render 参数变为 workspaceFileScopeId/path/priority，
 *                   返回 `RenderedDocumentBytes`）⇒ 本仓 `dshm-office2pdf` 已改注册 `officeKit`，
 *                   profile 停用项改为 `office-kit`。
 *                 ⇒ 本次升级只需重生成上表 + 更新矩阵；调用代码仅 office 服务名一处（已改）。
 *   0.2.3-alpha.2 —— 端侧当前基线（166 端点，2026-11-24 采集）。相对 0.2.2-rc.2（158）：**+8 / −0**，零形状/参数变化：
 *                 · 新增 `actionCards/act`、`connectorAccounts/{cancel,start,watch}`、`permissionPresets/set`、
 *                   `pluginRecommendations/describe`、`sessionStatus/{follow,mark}`；
 *                 · 全部属 alpha.1 引入的**新功能面**（Action 卡片、连接器账号、权限预设、插件推荐、会话状态/已读未读），
 *                   Whale 的 ArkTS 侧当前都**未接入**（无能力项、无 UI 入口）⇒ 只在基线里登记，不新增能力映射；
 *                 · rc.3/rc.4/rc.5 三版契约**零漂移**，基线一直停在 rc.2，故本次是 rc.2 之后第一次上表变更。
 *                 ⇒ 本次升级只需重生成上表 + 更新矩阵，**不动调用代码与能力映射**。
 *                 证据：`node tools/gen-compat-endpoints.mjs`（166 端点 / 20 流式 / 15 能力）+
 *                 `node tools/compat-drift.mjs` 实跑 **exit=0「无漂移」**（期望 166 / 基线 166）。
 *   0.3.0-rc.4 —— 端侧当前基线（172 端点，2026-12-21 采集）。相对 0.3.0-alpha.1（170）：**+2 / −0**，零形状/参数变化：
 *                 · 新增 `userQuestions/{holdTimeout,watchTimeout}`（提问卡片超时/等待；ArkTS 未接入）；
 *                 · 官方功能面：可选 bundle 21 → 19（移除 `dsh-cua-bundle`、`dsh-cua-mcp`；CUA 默认启用，端侧不适用），
 *                   `dsh` 直接依赖 99 → 98；已启用的 15 个可选 bundle 全部仍在；
 *                 · rc.2 上游修复旧 profile 中弃用 `agents` 配置导致启动失败（本仓 Host 侧 `migrateRemovedConfigKeys` 仍保留）；
 *                 · 契约之外：rc.1 起 Cordis 4.2.x、Session/PTC/工具接口等变更（rc.1 notes 为自 0.2.2-rc.5 累计口径）。
 *                 ⇒ 本次升级重生成上表 + 矩阵，调用代码与能力映射未变（新增端点端侧未接入）。
 *                 证据：`node tools/gen-compat-endpoints.mjs`（172 端点 / 21 流式 / 15 能力）+
 *                 `node tools/compat-drift.mjs` 实跑 **exit=0「无漂移」**（期望 172 / 基线 172）。
 *   0.3.0-alpha.1 —— 端侧历史基线（170 端点，2026-12-12 采集）。相对 0.2.3-alpha.4（168）：**+2 / −0**，零形状/参数变化：
 *                 · 新增 `agentPresets/composed`（预设组合查询）、`terminal/handBack`（终端从用户接管交还 Agent）；
 *                 · 官方功能面变化：新增「DeepSeek 会话导入 + 聊天模式」与「远程连接管理已登录设备/在线状态」；
 *                   可选 bundle 名单去掉 `dsh-deepseek-chat-import` 与 `dsh-client-ui-environment`，
 *                   新增 `dsh-client-ui-exec-host`（执行主机/目录选择，端侧未启用）；
 *                 · 性能改进（上游 release notes）：首页/插件页启动、会话初始化与**流式更新**、工作区文件搜索；
 *                 ⇒ 本次升级重生成上表 + 矩阵，调用代码与能力映射未变（新增端点端侧未接入）。
 *                 证据：`node tools/gen-compat-endpoints.mjs`（170 端点 / 20 流式 / 15 能力）+
 *                 `node tools/compat-drift.mjs` 实跑 **exit=0「无漂移」**（期望 170 / 基线 170）。
 *   0.2.3-alpha.4 —— 端侧当前基线（168 端点，2026-12-12 采集）。相对 0.2.3-alpha.3（167）：**+6 / −5**（净 +1），
 *                 **5 处端点改名（破坏性）**、零形状/参数变化：
 *                 · 改名：`session/{openWorkspacePath,canOpenWorkspacePath,workspacePathApplications}` →
 *                   `desktopFiles/{open,canOpen,applications}`；`session/modelCatalog` → `models/catalog`；
 *                   `session/initializeDefaultModel` → `models/initializeDefaultModel`；
 *                 · 新增：`workspace/archiveAllSessions`（工作区「归档所有会话」，ArkTS 侧未接入）；
 *                 · 影响面已修：`Aliases.ets` 的 `MODEL_CATALOG_ENDPOINT` 改指 `models/catalog`；
 *                   `gen-compat-endpoints.mjs` 能力表里 `session/modelCatalog`→`models/catalog`、
 *                   `session/canOpenWorkspacePath`→`desktopFiles/canOpen`；
 *                 · 另：原子写实现从 `dsh-fs-local` 搬到新包 `dsh-util-file-operations`（pack-core 补丁目标随之上移，不影响契约表）。
 *                 ⇒ 本次升级重生成上表 + 改上述别名/能力映射，**其余调用代码未动**。
 *                 证据：`node tools/gen-compat-endpoints.mjs`（168 端点 / 20 流式 / 15 能力）+
 *                 `node tools/compat-drift.mjs` 实跑 **exit=0「无漂移」**（期望 168 / 基线 168）。
 *   0.2.3-alpha.3 —— 端侧当前基线（167 端点，2026-12-01 采集）。相对 0.2.3-alpha.2（166）：**+1 / −0**，零形状/参数变化：
 *                 · 新增 `subagents/selectModelByUser`（子智能体按用户选择切换模型；alpha.3 新功能面，
 *                   Whale 的 ArkTS 侧未接入 ⇒ 只登记基线，不新增能力映射）；
 *                 · 语音/朗读/连接器的新端点经 `ctx.remote` 由 Web 前端直接消费（`speech/*` 等走 typert remote），
 *                   不在本表的能力映射范围内，未改变本表既有条目。
 *                 ⇒ 本次升级只需重生成上表 + 更新矩阵，**不动调用代码与能力映射**。
 *                 证据：`node tools/gen-compat-endpoints.mjs`（167 端点 / 20 流式 / 15 能力）+
 *                 `node tools/compat-drift.mjs` 实跑 **exit=0「无漂移」**（期望 167 / 基线 167）。
 */
const SUPPORTED_VERSIONS: string[] = [
  '0.3.0-rc.4',
  '0.3.0-alpha.1',
  '0.2.3-alpha.4',
  '0.2.3-alpha.3',
  '0.2.3-alpha.2',
  '0.2.2-rc.2',
  '0.2.2-rc.1',
  '0.2.1-alpha.1',
  '0.2.0-rc.2',
  '0.2.0-rc.1',
  '0.1.7-rc.2',
  '0.1.7-rc.1',
  '0.1.5-rc.2',
  '0.1.5-rc.1',
  '0.1.2-rc.1'
];

/** 协议骨架端点：缺任一个即视为不兼容（连基本会话都做不了） */
const PROTOCOL_SKELETON: string[] = ['session/list', 'session/create', 'session/prompt'];

/** 上表索引（构造时一次性建立） */
class Index {
  byKey: Map<string, DshEndpoint> = new Map();
  capabilities: Map<string, DshCapability> = new Map();
}

let index: Index | undefined;

function idx(): Index {
  if (index !== undefined) {
    return index;
  }
  const built: Index = new Index();
  for (let i = 0; i < DSH_ENDPOINTS.length; i++) {
    const e: DshEndpoint = DSH_ENDPOINTS[i];
    built.byKey.set(`${e.ns}/${e.method}`, e);
  }
  for (let i = 0; i < DSH_CAPABILITIES.length; i++) {
    const c: DshCapability = DSH_CAPABILITIES[i];
    built.capabilities.set(c.id, c);
  }
  index = built;
  return built;
}

/** 取 endpoint 定义（不存在返回 undefined） */
export function endpointOf(key: string): DshEndpoint | undefined {
  return idx().byKey.get(key);
}

/** 取能力定义 */
export function capabilityOf(id: string): DshCapability | undefined {
  return idx().capabilities.get(id);
}

/** 全部能力 id（供诊断页列出） */
export function allCapabilityIds(): string[] {
  const out: string[] = [];
  for (let i = 0; i < DSH_CAPABILITIES.length; i++) {
    out.push(DSH_CAPABILITIES[i].id);
  }
  return out;
}

/** 上表统计（诊断展示） */
export interface TableStats {
  endpoints: number;
  streamEndpoints: number;
  capabilities: number;
  /** 未被任何能力引用的端点数量（可能是我们尚未接入的功能） */
  unreferenced: number;
}

export function tableStats(): TableStats {
  let stream: number = 0;
  let unreferenced: number = 0;
  for (let i = 0; i < DSH_ENDPOINTS.length; i++) {
    const e: DshEndpoint = DSH_ENDPOINTS[i];
    if (e.stream) {
      stream++;
    }
    if (e.capabilities.length === 0) {
      unreferenced++;
    }
  }
  return {
    endpoints: DSH_ENDPOINTS.length,
    streamEndpoints: stream,
    capabilities: DSH_CAPABILITIES.length,
    unreferenced: unreferenced
  };
}

/** 当前兼容面绑定的上游身份 */
export function upstreamIdentity(): string {
  return UPSTREAM_IDENTITY.corePackage;
}

/** 兼容面采集时间（About/诊断页展示，证明「这份上表是什么时候、从哪个版本采集的」）。 */
export function upstreamCapturedAt(): string {
  return UPSTREAM_IDENTITY.capturedAt;
}

/** 受支持版本的展示文本（About 页用；顺序即优先级）。 */
export function supportedVersionsText(): string {
  return SUPPORTED_VERSIONS.join(' / ');
}

/**
 * 按参数形态构造 `args` 载荷。
 *
 * 这是「不再按方法名猜参数形状」的落点：形状来自生成描述符（D2 §8.6 教训 2）。
 * @param key endpoint（`ns/method`）
 * @param body 业务参数体（按形态装入 request / _request / 展开为具名）
 */
export function buildArgs(key: string, body: Object): Object | undefined {
  const e: DshEndpoint | undefined = endpointOf(key);
  if (e === undefined) {
    return undefined;
  }
  if (e.shape === ArgsShape.NONE) {
    const empty: Record<string, Object> = {};
    return empty as Object;
  }
  if (e.shape === ArgsShape.REQUEST) {
    const wrapped: Record<string, Object> = { 'request': body };
    return wrapped as Object;
  }
  if (e.shape === ArgsShape.UNDERSCORE_REQUEST) {
    const wrapped: Record<string, Object> = { '_request': body };
    return wrapped as Object;
  }
  // NAMED：body 必须已经是具名参数对象，直接使用
  return body;
}

/**
 * 无参调用所需的 args（用于探测）。
 * 仅对 ArgsShape.NONE 的端点返回空对象；其余返回 undefined（不可盲探）。
 */
export function probeArgs(key: string): Object | undefined {
  const e: DshEndpoint | undefined = endpointOf(key);
  if (e === undefined || e.shape !== ArgsShape.NONE) {
    return undefined;
  }
  const empty: Record<string, Object> = {};
  return empty as Object;
}

/**
 * 判定某能力是否可用。
 *
 * 三态语义（避免「未知」被误判成「不可用」）：
 *   - present：探测为 OK
 *   - absent：探测为 HTTP 404（上游确实没有）
 *   - unknown：尚未探测 / 探测失败但端点可能存在
 * 结论：requires 中出现 absent ⇒ 不可用；requires 全部 present 或 unknown ⇒ 可用（unknown 不阻断）。
 */
export function evaluateCapability(id: string, probes: ProbeTable): CapabilityState {
  const cap: DshCapability | undefined = capabilityOf(id);
  if (cap === undefined) {
    return { id: id, available: false, present: [], missing: [], unknown: [], hint: `未知能力 ${id}` };
  }
  const present: string[] = [];
  const missing: string[] = [];
  const unknown: string[] = [];

  for (let i = 0; i < cap.requires.length; i++) {
    classify(cap.requires[i], probes, present, missing, unknown);
  }
  // 可选端点只统计，不影响可用性
  const optionalUnknown: string[] = [];
  for (let i = 0; i < cap.optional.length; i++) {
    classify(cap.optional[i], probes, present, missing, optionalUnknown);
  }

  const available: boolean = missing.length === 0;
  const hint: string = available
    ? ''
    : `${cap.missingHint}（缺少端点：${missing.join('、')}）`;
  return { id: id, available: available, present: present, missing: missing, unknown: unknown, hint: hint };
}

function classify(key: string, probes: ProbeTable, present: string[], missing: string[],
  unknown: string[]): void {
  const state: EndpointProbe | undefined = probes.entries.get(key);
  if (state === EndpointProbe.OK) {
    present.push(key);
    return;
  }
  if (state === EndpointProbe.ABSENT) {
    missing.push(key);
    return;
  }
  unknown.push(key);
}

/**
 * 版本判定。
 * @param hostVersion 从 Host 侧读到的核心包版本（未知时传空串）
 * @param probes 探测表（用于协议骨架判定）
 */
export function checkVersion(hostVersion: string, probes: ProbeTable): VersionCheck {
  // 骨架缺失优先于版本号：版本号可能读不到，但端点缺失是可确定的事实
  const skeletonMissing: string[] = [];
  for (let i = 0; i < PROTOCOL_SKELETON.length; i++) {
    const key: string = PROTOCOL_SKELETON[i];
    if (probes.entries.get(key) === EndpointProbe.ABSENT) {
      skeletonMissing.push(key);
    }
  }
  if (skeletonMissing.length > 0) {
    return {
      verdict: VersionVerdict.INCOMPATIBLE,
      message: `该 Host 缺少协议骨架端点：${skeletonMissing.join('、')}`,
      advice: '这通常意味着 Host 版本过旧或不是 dsh Web 表层。请升级 Host 到受支持版本后重试。'
    };
  }
  if (hostVersion.length === 0) {
    return {
      verdict: VersionVerdict.UNVERIFIED,
      message: '未能读取 Host 版本号',
      advice: `本客户端已验证的上游版本为 ${SUPPORTED_VERSIONS.join('、')}；当前仍可继续使用，功能按端点探测结果降级。`
    };
  }
  for (let i = 0; i < SUPPORTED_VERSIONS.length; i++) {
    if (SUPPORTED_VERSIONS[i] === hostVersion) {
      return {
        verdict: VersionVerdict.SUPPORTED,
        message: `Host 版本 ${hostVersion} 在受支持矩阵内`,
        advice: ''
      };
    }
  }
  return {
    verdict: VersionVerdict.UNVERIFIED,
    message: `Host 版本 ${hostVersion} 未经验证（受支持：${SUPPORTED_VERSIONS.join('、')}）`,
    advice: '可继续使用；若出现功能异常，请先按端点探测结果判断是能力缺失还是协议漂移。'
  };
}

/** 空探测表 */
export function emptyProbeTable(): ProbeTable {
  return { entries: new Map<string, EndpointProbe>(), probedAt: 0 };
}
