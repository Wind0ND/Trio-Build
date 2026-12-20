# hiro 与官方上游的维护边界

用户明确要求（2026-11-30）：自有功能独立维护；同步上游不能覆盖或悄悄改变自有功能。保留真实 upstream 合并历史，不把定制分支整体替换为官方目录，也不另抄一套官方治疗配置实现。

2026-12-04补充：已有及新增定制功能统一登记于 `HiroExtensions/FEATURES.md`，扩展菜单/搜索由 `HiroExtensions/FeatureCatalog.swift` 维护；所有者仍为各独立模块，宿主只保留必要接入。新增实际低血糖持续响铃及共享暂停规则（默认15分钟，56支持自定义）由 `HiroExtensions/LowGlucoseAlarmPolicy.swift` 独立维护。同步前后须核对扩展路由、工程成员及相应回归，不通过复制上游功能或搬走原生日常设备操作来伪造独立。

当前官方同步点：nightscout/Trio dev `10c36fc0cba0f9baf441c7ab5dcafecdd1befce9`（1.0.2.133）；同步前 hiro57 清理分支：`faf6325ec43d6efdb45846d942caa0208be7de95`。

自有模块以 `HiroExtensions`、`HiroBranding`、`HiroCore`、`OttaiKit`、`AiDEXKit`、`CGMSetupKit`、`BackgroundKeepAliveKit`、`PrivacyKit` 及移宇 `MedtrumKit` 定制代码为独立维护对象。上游合并阶段保留既有目录；之后用户另行要求 AiDEX X 正式直连，新增原生协议/连接归 AiDEXKit，宿主适配位于 `Trio/Sources/APS/CGM/AiDEX`，在设备目录与统一诊断处接入。个人传感器序列号不得写死。其他既有模块不因 AiDEX 接入改写，日志策略单独维护。

共享接入点的合并必须人工核对：APS执行上下文/延期脉冲及取消保护、CGM真实/模拟数据归属、App后台与恢复入口、警报occurrence/静默例外/历史锁顺序、实时活动隐私、外部剂量持久化、工程目标与本地包依赖。官方治疗配置由官方模块维护，自有接入仅保留必要适配。

历史 CoreData 模型不能覆盖。本次保留v1/v2，V3合并上游治疗配置与hiro归属字段；发布检查必须包含旧SQLite数据迁移。

同步验收包含：完整App与移宇驱动测试、算法/生命周期测试、独立模块与iOS编译、120/128/144小时边界、警报记录并发、隐私与用餐提醒的取消/切换时序。实际通过与跳过分开记录。沿用用户既有授权：全部所需检查通过后发布到既有内部TestFlight组。

重复正常日志只在诊断输出层合并；不能据此跳过持久化、设备指令、心跳或警报。设备恢复读取的完整状态/输注证据不得省略。

配置切换接入采用共享执行互斥及therapy revision：等待当前闭环结束，阻止配置写入期间启动新闭环；完成/失败释放后才重算。首次计算与延期重试核对revision；已经接受并持久化的脉冲计划继续沿用原有配套段、到期取消、IOB及警报语义，不声称revision会撤销这类既有计划。

2026-12-01 CGM流程移植：微泰原生激活与附近发现继续归AiDEXKit及宿主AiDEX目录；硅基完整实现独立归HiroSibionicsKit（MIT来源JetFoxy/SibionicsKit 50ec3eaf，保留NOTICE和Vendor算法原始声明）。欧态只扩展自有激活流程，协议事实独立实现，不复制GPL参考驱动。CGM数据仍统一进入现有PluginSource/FetchGlucoseManager/GlucoseStorage；本轮不修改过滤、平滑、闭环节奏或泵保护。用户明确这轮先小验证发真机，完整回归在反馈之后，不把小验证写成完整验收。

GS1软件延期选择仍由HiroSibionicsKit独立维护；旧45/46的较长会话窗口并非一个默认关闭的选项，不得将新开关描述成已验证的设备寿命写入或回读。脉冲历史来源归MedtrumLifecycleKit，宿主仅接入来源与显示元数据；旧版本未保存该来源，无法可靠追溯的旧记录保留原色，不能按短时长、速率或当前模式猜测补标。

2026-12-10 BUILD56：所有闹钟时间覆盖、共享低值暂停和前台横幅显示由HiroExtensions/AlarmControlsPolicy.swift、AlarmControlsSettingsView.swift、AlarmControlsIntegration.swift维护。查看/通知正文统一原警报记录，Stop不导航；餐时原生与备用停止保持计划身份，闭环提醒持久计划仍由原窗口所有者维护。普通通知系统声音不受自定义时长控制。上游合并须保留新Stop与旧序列化动作兼容、隐私保护及原始首次保护截止，不把阶段流水的旧状态当当前发布状态。56源码81799cc，文档收口与应用发布分开；详见F:/Codex/projects/Trio-hiro/HANDOVER.md。

## 2026-12-13 同步 dev.133

从 dev.100 (`4df4e806`) 合并 202 个提交。上游用 G6SensorKit 替换 CGMBLEKit，移除 G5，新增 TandemKit。保留本地 MedtrumKit，未用上游子模块覆盖。Swinject 同步解析器统一使用上游 TrioApp.makeResolver。关停遥测仍停止发送。上游许可与历史声明见 LICENSE.txt 和 NOTICE.md。

逐条停止提醒沿用上游按类型或设备级别处理的规则，当前低值共用暂停、通知身份和过期检查仍归 Hiro。原生 fallingFast / risingFast 缺省关闭，Hiro 原始采样规则及开关保持。两者的计算窗口、配置与提醒身份独立，时长分类与隐私颜色按方向复用。

下次同步先对照 merge-base 检查共享路径，核对本地移宇目录、App/Watch 工程目标、依赖锁定版本和依赖翻译覆盖。运行 `python3 scripts/check_extension_boundaries.py`、`python3 scripts/apply_zh_hans.py --check` 和 `python3 HiroExtensionsTests/run.py`，随后在同一提交执行完整与定向 Xcode 测试。发布状态以对应 Actions 记录为准。

## 2026-12-20 同步 1.1.0.2

从 `10c36fc0cba0f9baf441c7ab5dcafecdd1befce9`（`1.0.2.133`）以真实合并历史（`git merge --no-ff`）同步至 `nightscout/Trio` `dev` `9c98a2e2d5f1a777c870ad9916af02f22d90f418`（`1.1.0.2`），引入 UKF `GlucoseSmoothing`、统计 PDF 导出升级、音频防主线程卡顿重构、泵删除清理及泵历史查询窗口保护，同时更新 `G6SensorKit`、`LibreTransmitter`、`TandemKit` 子模块指针。保留本地 `MedtrumKit`、自有独立包与 `HiroExtensions`、`Config.xcconfig` 品牌入口、`fastlane/Fastfile` 中性双语发布约束、`build_trio.yml` 18 项门禁与 `macos-26-intel` 构建机、`CriticalAlertAudioPlayer` 时长与失败停震语义、`GlucoseStorage`/`PumpHistoryStorage` 真实/模拟归属及 `Localizable.xcstrings`/`InfoPlist.xcstrings` 自有键与简体中文覆盖；`hiro_ci.yml` 同步纳入 `GlucoseSmoothing` 包测试。
