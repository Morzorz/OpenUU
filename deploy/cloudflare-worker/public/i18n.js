(() => {
  const STORAGE_KEY = "openuu_lang";
  const SUPPORTED = ["zh-Hans", "zh-Hant", "en", "ja", "ko", "de", "es", "fr", "pt-BR", "ru"];

  function normalizeLang(raw) {
    if (!raw || typeof raw !== "string") return null;
    const s = raw.trim().toLowerCase().replace(/_/g, "-");
    if (s === "zh-hant" || s === "zh-tw" || s === "zh-hk" || s === "zh-mo" || s.startsWith("zh-hant-")) {
      return "zh-Hant";
    }
    if (s === "zh" || s === "zh-hans" || s === "zh-cn" || s === "zh-sg" || s.startsWith("zh-hans-") || s.startsWith("zh-")) {
      return "zh-Hans";
    }
    if (s === "ja" || s.startsWith("ja-")) return "ja";
    if (s === "ko" || s.startsWith("ko-")) return "ko";
    if (s === "de" || s.startsWith("de-")) return "de";
    if (s === "es" || s.startsWith("es-")) return "es";
    if (s === "fr" || s.startsWith("fr-")) return "fr";
    if (s === "pt" || s.startsWith("pt-")) return "pt-BR";
    if (s === "ru" || s.startsWith("ru-")) return "ru";
    if (s === "en" || s.startsWith("en-")) return "en";
    return null;
  }

  function detectInitialLang() {
    try {
      const q = new URLSearchParams(window.location.search).get("lang");
      const fromQuery = normalizeLang(q);
      if (fromQuery) return fromQuery;
    } catch {}

    try {
      const saved = normalizeLang(window.localStorage.getItem(STORAGE_KEY));
      if (saved) return saved;
    } catch {}

    const list = Array.isArray(navigator.languages) && navigator.languages.length
      ? navigator.languages
      : [navigator.language || "zh-Hans"];
    for (const item of list) {
      const n = normalizeLang(item);
      if (n) return n;
    }
    return "en";
  }

  const DICT = {
    "zh-Hans": {
      "html.lang": "zh-CN",
      "page.title": "OpenUU — 把另一台电脑上的软件，直接拉到眼前用",
      "page.desc": "OpenUU 是完全免费的远程控制工具。不只是远程桌面，更能把家里或公司电脑上的某一个软件窗口单独拉到当前屏幕上并排使用，也支持在电脑桌面直接远程操控安卓手机，覆盖 Mac、Windows、安卓与 iPhone / iPad。",
      "og.title": "OpenUU — 把另一台电脑或手机，直接拉到眼前用",
      "og.desc": "完全免费的开源远程控制软件：支持把远端 Mac / Windows 电脑的单个软件窗口单独拉到当前屏幕并排使用，也支持免 Root 远程操控安卓手机，全平台覆盖 Mac、Windows、安卓与 iPhone / iPad。",

      "nav.aria": "页面导航",
      "nav.why": "好在哪",
      "nav.how": "怎么用",
      "nav.download": "免费下载",
      "nav.faq": "常见问题",
      "nav.gh_aria": "前往 GitHub 开源仓库",
      "nav.download_btn": "下载",
      "lang.aria": "切换语言",
      "lang.label": "简体中文",
      "lang.short": "简",

      "hero.oss_pill": "100% 免费开源 · 查看 GitHub 源码 ›",
      "hero.h1": "把另一台电脑上的软件，<br />直接拉到眼前用。",
      "hero.sub": "免费、顺手的远程控制工具。不只是远程整块屏幕——你可以只把家里或公司电脑上的<strong>某一个窗口</strong>（比如聊天、文件夹、浏览器）单独拉过来并排用，也能把<strong>安卓手机屏幕</strong>直接拉成电脑桌面上的独立小窗顺手操控。",
      "hero.dl.macos": "免费下载 Mac 版",
      "hero.dl.windows": "免费下载 Windows 版",
      "hero.dl.android": "免费下载安卓版",
      "hero.dl.ios": "下载 iPhone / iPad 版",
      "hero.more.desktop": "查看全部平台与手机版 ›",
      "hero.more.mobile": "查看 Mac / Windows 电脑版 ›",
      "hero.r1": "支持 Mac · Windows · iOS · 安卓",
      "hero.r2": "完全免费不限速",
      "hero.r3": "支持 10 种语言",
      "hero.ver_prefix": "当前版本 ",

      "stage.tablist_aria": "使用效果对比",
      "stage.mode_single": "OpenUU 单窗口同屏",
      "stage.mode_single_extra": "（自动演示中）",
      "stage.mode_legacy": "传统远程桌面",
      "stage.mode_legacy_extra": "（对比痛点）",
      "stage.s0": "1. 打开 OpenUU 输入代码连接",
      "stage.s1": "2. 点选「微信」单独拉出窗口",
      "stage.s2": "3. 从公司电脑直接拖照片进群发送",
      "stage.s3": "4. 顺手勾掉本机待办",
      "stage.l0": "1. 整块大屏缩成 52%，小字模糊费眼",
      "stage.l1": "2. 上下两排程序坞重叠，极易点错",
      "stage.l2": "3. 大黑框挡住本地软件，无法对照",

      "mac.menu_file": "文件",
      "mac.menu_edit": "编辑",
      "mac.menu_view": "显示",
      "mac.menu_window": "窗口",
      "mac.menu_help": "帮助",
      "mac.connected_1": "OpenUU 已连 1 台电脑",
      "mac.connected_2": "OpenUU 已连 2 台电脑",
      "mac.clock": "11月21日 周六 14:30",

      "notif.group": "家人群 (5)",
      "notif.from": "来自 家里电脑 · 刚刚",
      "notif.text": "老妈：三亚拍的全家福原图发群里呗？",
      "drag.file": "三亚海边全家福_原图.jpg",

      "pill.local": "当前电脑",
      "pill.from_home": "来自 家里电脑",
      "pill.from_office": "来自 公司电脑",

      "notes.label": "备忘录",
      "notes.title": "备忘录",
      "notes.sub_left": "iCloud · 个人备忘",
      "notes.sub_right": "已同步",
      "notes.date": "2026年11月21日 14:22",
      "notes.todo_title": "周末收尾清单",
      "notes.t1": "整理下周例会汇报提纲",
      "notes.t2": "核对公司电脑里的 11 月报销单",
      "notes.t3": "把三亚全家福原图发到家人群",
      "notes.callout": "小贴士：照片在公司电脑备份盘里，直接从右边窗口拖进中间微信就能发。",

      "ouu.win_title": "OpenUU — 远程控制",
      "ouu.brand_title": "连接远程电脑",
      "ouu.brand_sub": "输入对方电脑上的 9 位数字与密码",
      "ouu.code_label": "设备代码（家里电脑）",
      "ouu.code_ph": "例如 996 007 886",
      "demo.code": "996 007 886",
      "ouu.pwd_label": "访问密码（首次配对后自动记住）",
      "ouu.pwd_ph": "输入访问密码",
      "ouu.connect_btn": "连接设备",
      "ouu.connecting_btn": "正在连接家里电脑…",
      "ouu.foot_tip": "支持单独拉出某个软件窗口，也可进入整屏桌面",
      "ouu.connected_banner": "● 已连上：家里电脑 (Mac mini)",
      "ouu.connected_rtt": "直连 · 9 ms",
      "ouu.picker_hint": "不用开整块桌面，点选要拉过来的窗口：",
      "ouu.app_wx_ico": "微",
      "ouu.app_wx": "微信",
      "ouu.app_running": "正在运行 · 应用窗口",
      "ouu.pull_window": "单独拉出窗口",
      "ouu.app_safari_ico": "浏",
      "ouu.app_safari": "Safari 浏览器",
      "ouu.pull_short": "单独拉出",
      "ouu.app_desk_ico": "桌",
      "ouu.app_desk": "整屏远程桌面",
      "ouu.app_desk_sub": "显示完整远端屏幕",
      "ouu.enter_desk": "进入桌面",

      "wx.label": "微信 — 家里电脑",
      "wx.title": "微信",
      "wx.search": "搜索",
      "wx.ava_fam": "家",
      "wx.conv_fam": "一家人 (5)",
      "wx.preview_init": "老妈: 原图发群里",
      "wx.preview_img": "我: [图片]",
      "wx.preview_sent": "我: 刚直接拖进群里啦",
      "wx.ava_prop": "物",
      "wx.conv_prop": "管家小李",
      "wx.sub_prop": "快递放驿站啦",
      "wx.ava_ft": "传",
      "wx.conv_ft": "文件传输助手",
      "wx.sub_ft": "[图片]",
      "wx.header_fam": "相亲相爱一家人 (5)",
      "wx.ava_mom": "妈",
      "wx.msg_mom": "上次去三亚拍的全家福原图存哪啦？发群里我洗一张摆客厅～",
      "wx.ava_me": "我",
      "wx.photo_art": "三亚海边全家福",
      "wx.photo_name": "原图.jpg",
      "wx.photo_meta": "6.8 MB · 已发送",
      "wx.msg_me": "刚直接拖进群里啦，原图超清楚！",
      "wx.drop_mask": "松开即可发送至「家里电脑 · 微信」",
      "wx.typing": "直接用当前电脑输入法打字…",
      "wx.send": "发送",

      "finder.label": "访达 — 公司电脑",
      "finder.title": "资料与相册备份",
      "finder.fav": "个人收藏",
      "finder.desktop": "桌面",
      "finder.downloads": "下载",
      "finder.backup": "备份盘",
      "finder.locations": "位置",
      "finder.office_pc": "公司电脑",
      "finder.col_name": "名称",
      "finder.col_size": "大小",
      "finder.f1": "三亚海边全家福_原图.jpg",
      "finder.f2": "11月费用报销单.xlsx",
      "finder.f3": "年度品牌方案终稿.pdf",
      "finder.f4": "周一汇报演示文稿.key",
      "finder.foot_left": "共 4 项 · 可直接跨窗口拖拽",
      "finder.foot_right": "可用 412 GB",

      "legacy.active_name": "传统远程桌面客户端",
      "legacy.notes_title": "备忘录（被大黑框遮挡）",
      "legacy.notes_desc": "想一边看手头的清单、一边操作远端电脑？传统远程软件一个大窗口直接盖住大半个屏幕，只能来回最小化切换。",
      "legacy.viewer_bar": "传统远程桌面 — 正在控制：家里电脑 (3840×2160 缩至 52%)",
      "legacy.viewer_limit": "● 非会员标清限速",
      "legacy.strip_fit": "适应窗口 (52%)",
      "legacy.strip_qual": "画质：流畅 (受限)",
      "legacy.strip_nested": "整屏桌面套桌面",
      "legacy.menubar": " 微信 文件 编辑 窗口（第二层远端菜单栏）",
      "legacy.tiny1_bar": "家人群 (5) — 画面被缩小字发虚",
      "legacy.tiny1_msg": "老妈：上次去三亚拍的全家福原图存哪啦？发群里我洗一张…",
      "legacy.tiny1_hint": "（整块 4K 屏幕挤在小窗里，字小看不清）",
      "legacy.tiny2_bar": "远端桌面杂乱窗口",
      "legacy.tiny2_msg": "所有没用的背景窗口和桌面图标全被一起传过来，无法只拿单个软件出来，也没法同时把公司电脑的文件直接拖进来。",
      "legacy.second_dock_title": "第二层远端程序坞",
      "legacy.toast_0": "整块 4K 大屏缩成 52%，小字发虚看不清",
      "legacy.toast_1": "上下两排程序坞叠在一起，极易误点",
      "legacy.toast_2": "大黑框挡住手头软件，也没法跨两台电脑拖文件",

      "dock.aria": "底部程序坞演示",
      "dock.notes": "本机：备忘录",
      "dock.wx": "来自家里电脑：微信",
      "dock.files": "来自公司电脑：访达",

      "why.h2": "用起来就像自己的电脑一样自然",
      "why.sub": "不需要懂任何网络知识，装好就能连，所有贴心细节都替你想好了。",
      "why.c1_h3": "只拉你要用的那个窗口",
      "why.c1_p": "不用在公司电脑登录私人聊天账号，也不用把整块远端屏幕缩成小框。无论远端是 Mac 还是 Windows，需要哪个软件就单独拉哪个过来，底下程序坞或任务栏还会同步独立图标与消息红点。",
      "why.c2_h3": "真免费，不限画质不限速",
      "why.c2_p": "没有“开会员才给高清流畅画面”的收费墙，也没有弹窗广告。不管是在同一个房间连 Wi-Fi，还是跨城市远程连接，都会自动走最快路线，画面清晰跟手。",
      "why.c3_h3": "声音剪贴板互通，隐私有保障",
      "why.c3_p": "跨 Mac 与 Windows 复制文字、截图或拖文件直接互通，自动映射 Ctrl 与 ⌘ 快捷键，还能同步远端声音并让被控电脑自动静音。全程端到端加密，外人输错密码自动锁定。",

      "mob.h3": "出门用手机控电脑，桌前也能用电脑直接控安卓手机",
      "mob.desc": "在路上拿 iPhone、iPad 或安卓随时连回 Mac / Windows 处理急事；坐在电脑前，也能把安卓手机画面直接拉成桌面上的独立竖屏窗口，免 Root 点击滑动与回消息。",
      "mob.p1": "<strong>安卓免 Root 被控上线：</strong>开启无障碍与录屏后，电脑鼠标点击拖拽、滚轮滑动、本地中文输入法打字与内录声音同步全可用",
      "mob.p2": "<strong>手机控电脑超顺手：</strong>横屏自动无黑边铺满，像浏览器标签页一样切换多个电脑窗口，右键浮层菜单原位可点",
      "mob.p3": "<strong>应用直达与文件互传：</strong>电脑端可一键拉起手机已安装 App，手机相册与电脑文件、双向剪贴板随时互传",
      "mob.pad_aria": "手机与平板横屏操控示意",
      "mob.tab1": "公司方案.docx",
      "mob.tab2": "聊天窗口",
      "mob.online": "● 已连接",
      "mob.gest_title": "专为触屏优化的顺手手势",
      "mob.gest_desc": "既可以直接用手指点屏幕，也可以切换成笔记本一样的「虚拟触控板」精细移动鼠标指针。",
      "mob.g1": "双指轻点 = 鼠标右键",
      "mob.g2": "双指捏合 = 放大看清小字",
      "mob.g3": "长按拖动 = 拖文件 / 选文字",
      "mob.g4": "三指轻点 = 呼出中文键盘",

      "how.h2": "怎么用？三步就连上",
      "how.sub": "不用注册繁琐的账号，两台设备装好软件就能直接配对。",
      "how.s1_h3": "在被控设备上开启「允许控制」",
      "how.s1_p": "在你想远程访问的那台 Mac、Windows 电脑或安卓手机上打开 OpenUU，点一下开启被控，屏幕上会自动显示本机的 <strong>9 位数字代码</strong>和访问密码。",
      "how.s2_h3": "在另一台设备上输入代码",
      "how.s2_p": "打开你手头的另一台 Windows、Mac、手机或平板：如果连着同一个 Wi-Fi，直接点列表里出现的电脑名字；如果出门在外，输入那 9 位数字和密码即可。",
      "how.s3_h3": "挑选窗口或进入桌面",
      "how.s3_p": "连上之后，想单独拉哪个软件出来用就点哪个，也可以一键进入完整桌面。第一次连过之后会自动存好，以后点一下直接秒连。",

      "dl.h2": "免费下载 OpenUU",
      "dl.sub_prefix": "系统已自动为你标出适合当前设备的安装包（最新版本 ",
      "dl.sub_suffix": "，四端均内置 10 种语言）。",
      "dl.rec": "适合当前设备",
      "dl.mac_title": "Mac 电脑版",
      "dl.mac_desc": "既能控制别的 Mac / Windows 电脑，也能让别的设备连回来。适合 M1 / M2 / M3 / M4 系列芯片苹果电脑（macOS 14 及以上）。",
      "dl.mac_btn": "下载 Mac 版 (.dmg)",
      "dl.win_title": "Windows 电脑版",
      "dl.win_desc": "既能控制别的 Mac / Windows 电脑，也能让别的设备连回来。同时提供标准安装版与免安装便携版，适合 Windows 10 / 11（64 位）。",
      "dl.win_btn": "下载安装版 (.exe)",
      "dl.win_zip": "免安装便携版 (.zip) ›",
      "dl.and_title": "安卓手机 / 平板",
      "dl.and_desc": "双向全能：既能远控电脑与手机，也能开启「基础整屏」或「多窗口增强模式」，在电脑上同时拉出多个独立手机 App 与微信分身窗口（Android 8.0+）。",
      "dl.and_btn": "下载安卓版 (.apk)",
      "dl.ios_title": "iPhone / iPad",
      "dl.ios_desc": "用 iPhone 或 iPad 远程控制你的 Mac 或 Windows 电脑。暂未上架应用商店，提供安装包供爱思助手 / AltStore / SideStore 安装。",
      "dl.ios_btn": "下载安装包 (.ipa)",
      "dl.sub_q": "需要查看历史版本、SHA-256 校验值或自行编译？",
      "dl.sub_rel": "GitHub Releases 全部版本 ›",
      "dl.sub_src": "查看开源代码 ›",

      "faq.q1": "Mac / Windows 第一次打开弹出系统安全提醒怎么办？",
      "faq.a1_intro": '这是因为 OpenUU 是个人免费开源作品（<a href="https://github.com/onekb/OpenUU" target="_blank" rel="noopener noreferrer" class="inline-link">全部源码在 GitHub 公开可查</a>），暂时没有每年付费购买苹果或微软的商业企业签名证书，属于系统的正常首次提醒，软件本身完全安全。<br /><strong>Windows 电脑：</strong>双击运行安装版 <code>OpenUU-*-Setup.exe</code>（或解压便携版双击 <code>OpenUU.exe</code>），若弹出蓝色 SmartScreen 窗口，点击<strong>「更多信息」→「仍要运行」</strong>即可直接打开（无需安装额外依赖；若需远控以管理员权限运行的软件窗口，可在设置内一键以管理员身份重启）。<br /><strong>Mac 电脑（方式一）：</strong>在弹窗点「完成」，然后打开 Mac 的<strong>「系统设置 → 隐私与安全性」</strong>，滑到最底部点一下<strong>「仍要打开」</strong>即可。<br /><strong>Mac 电脑（方式二，最快）：</strong>把 OpenUU 拖进「应用程序」文件夹后，打开「终端」粘贴下面这行命令回车，就能直接打开：',
      "faq.copy_cmd": "复制命令",
      "faq.copied": "已复制",
      "faq.q2": "安卓手机怎么开启被控？能不能把多个手机 App 和微信分身拉成独立窗口？",
      "faq.a2": "OpenUU 安卓被控端支持<strong>双模式</strong>，无需连接电脑数据线，也无需安装额外辅助工具：<br /><strong>模式一 · 基础整屏模式（零配置即开即用）：</strong>开启「OpenUU 远程触控服务」后点击「开启被控」，系统会自动锁定整屏共享，适合直接在电脑上查看并操控整台手机屏幕。<br /><strong>模式二 · 多窗口增强模式（推荐）：</strong>在首页切到「多窗口增强模式」，按提示通过 Android 11+ 本机「无线调试」在下拉通知栏填入一次 6 位配对码即可激活（重启手机前持续有效，已获取 Root 设备可一键激活）。激活后无需录屏弹窗与无障碍授权，即可在 Mac / Windows 桌面上<strong>同时把多个手机 App 拉成互不干扰的独立窗口并发运行</strong>，并且自动将「微信」与「微信 (分身)」拆分为独立图标直开，不再弹出「打开哪个」选择框。",
      "faq.q3": "真的完全免费吗？以后会不会限速或收费？",
      "faq.a3": '完全免费，没有 VIP 会员分级，也不会人为限制你的画面清晰度和帧率。只要两台设备网络条件允许，软件会自动让它们直接点对点传输，把你家宽带的速度跑满。而且全部源代码都在 <a href="https://github.com/onekb/OpenUU" target="_blank" rel="noopener noreferrer" class="inline-link">GitHub 公开</a>，任何人都可以监督。',
      "faq.q4": "远程连接安全吗？别人会不会猜中我的 9 位数字连进来？",
      "faq.a4": "非常安全。除了 9 位数字代码外，必须同时输入你电脑上的访问密码才能发起连接；如果有人连续输错密码，系统会自动暂时封锁尝试。并且所有画面和操作都是端到端加密的，中间任何服务器都无法偷看你的屏幕内容。",
      "faq.q5": "进阶选项：我想自己搭建专属私有服务器，或者查看开源代码？",
      "faq.a5_intro": 'OpenUU 默认装好就能直接跨网使用，普通用户无需折腾任何配置。如果你是技术爱好者、或者公司内部希望 100% 私有化部署，可以查看 <a href="https://github.com/onekb/OpenUU" target="_blank" rel="noopener noreferrer" class="inline-link">GitHub 开源仓库</a>，或者直接复制下方提示词发给 AI 助手帮你全自动部署：',
      "faq.copy_prompt": "复制一键部署提示词",

      "oss.title": "开源不易，去 GitHub 点颗 Star 支持一下？",
      "oss.desc": "OpenUU 完全免费开源、无广告无套路，现已完整支持 Mac、Windows、iPhone / iPad 与安卓全平台互控及 10 种语言。欢迎前往 GitHub 查看源码、点颗 Star 支持持续迭代，或在 Issues 交流反馈。",
      "oss.star_btn": "前往 GitHub 点 Star",
      "oss.issue_btn": "提建议 / 反馈问题",

      "footer.tagline": "OpenUU · 免费开源的远程控制工具",
      "footer.gh": "开源主页 (GitHub)",
      "footer.releases": "历史版本下载",
      "footer.issues": "意见反馈",
      "footer.health": "连接服务状态",
      "footer.health_ok": "连接服务运行正常 ({ms}ms)",

      "self_host_prompt": `请帮我部署一套私有的 OpenUU 跨网寻址（Coord）与打洞中继（Relay）服务器。
开源仓库地址：https://github.com/onekb/OpenUU （请先拉取或阅读仓库下的 deploy/ 目录与 README.md）。

部署要求：
1. 云服务器方案请参考 \`deploy/docker-compose.yml\`、\`deploy/Dockerfile.coord\` 与 \`deploy/Caddyfile\`；零暴露公网 IP 方案请参考 \`deploy/cloudflare-worker\` 与 \`deploy/cloudflare-relay-worker\`（Cloudflare Workers + D1 + Tunnel）。
2. 先向我确认服务器 SSH 信息与解析好的 Coord / Relay 二级域名（或是否采用纯 IP 自签证书 / Cloudflare 方案）。
3. 自动完成容器构建启动、HTTPS 证书签发、端口放行（TCP 80/443，UDP 443/3478/7842）及中继鉴权 Bearer Token 配置，并验证 \`/health\` 接口返回正常。
4. 部署完成后，直接输出需要填入 OpenUU「网络与日志」页面的三项配置：设备码寻址 (Coord URL)、打洞与中继 (Relay URL)、中继鉴权 Token。`
    },

    "zh-Hant": {
      "html.lang": "zh-TW",
      "page.title": "OpenUU — 把另一台電腦上的軟體，直接拉到眼前用",
      "page.desc": "OpenUU 是完全免費的遠端控制工具。不只是遠端桌面，更能把家裡或公司電腦上的某一個軟體視窗單獨拉到目前螢幕上並排使用，也支援在電腦桌面直接遠端操控 Android 手機，涵蓋 Mac、Windows、Android 與 iPhone / iPad。",
      "og.title": "OpenUU — 把另一台電腦或手機，直接拉到眼前用",
      "og.desc": "完全免費的開源遠端控制軟體：支援把遠端 Mac / Windows 電腦的單個軟體視窗單獨拉到目前螢幕並排使用，也支援免 Root 遠端操控 Android 手機，全平台涵蓋 Mac、Windows、Android 與 iPhone / iPad。",

      "nav.aria": "頁面導覽",
      "nav.why": "好在哪",
      "nav.how": "怎麼用",
      "nav.download": "免費下載",
      "nav.faq": "常見問題",
      "nav.gh_aria": "前往 GitHub 開源倉庫",
      "nav.download_btn": "下載",
      "lang.aria": "切換語言",
      "lang.label": "繁體中文",
      "lang.short": "繁",

      "hero.oss_pill": "100% 免費開源 · 查看 GitHub 原始碼 ›",
      "hero.h1": "把另一台電腦上的軟體，<br />直接拉到眼前用。",
      "hero.sub": "免費、順手的遠端控制工具。不只是遠端整塊螢幕——你可以只把家裡或公司電腦上的<strong>某一個視窗</strong>（例如聊天、資料夾、瀏覽器）單獨拉過來並排使用，也能把 <strong>Android 手機畫面</strong>直接拉成電腦桌面上的獨立小窗順手操控。",
      "hero.dl.macos": "免費下載 Mac 版",
      "hero.dl.windows": "免費下載 Windows 版",
      "hero.dl.android": "免費下載 Android 版",
      "hero.dl.ios": "下載 iPhone / iPad 版",
      "hero.more.desktop": "查看全部平台與手機版 ›",
      "hero.more.mobile": "查看 Mac / Windows 電腦版 ›",
      "hero.r1": "支援 Mac · Windows · iOS · Android",
      "hero.r2": "完全免費不限速",
      "hero.r3": "支援 10 種語言",
      "hero.ver_prefix": "目前版本 ",

      "stage.tablist_aria": "使用效果對比",
      "stage.mode_single": "OpenUU 單視窗同螢幕",
      "stage.mode_single_extra": "（自動示範中）",
      "stage.mode_legacy": "傳統遠端桌面",
      "stage.mode_legacy_extra": "（對比痛點）",
      "stage.s0": "1. 開啟 OpenUU 輸入代碼連線",
      "stage.s1": "2. 點選「LINE」單獨拉出視窗",
      "stage.s2": "3. 從公司電腦直接拖曳照片進群傳送",
      "stage.s3": "4. 順手勾掉本機待辦",
      "stage.l0": "1. 整塊大螢幕縮成 52%，小字模糊費眼",
      "stage.l1": "2. 上下兩排 Dock 重疊，極易誤點",
      "stage.l2": "3. 大黑框擋住本機軟體，無法對照",

      "mac.menu_file": "檔案",
      "mac.menu_edit": "編輯",
      "mac.menu_view": "顯示方式",
      "mac.menu_window": "視窗",
      "mac.menu_help": "輔助說明",
      "mac.connected_1": "OpenUU 已連 1 台電腦",
      "mac.connected_2": "OpenUU 已連 2 台電腦",
      "mac.clock": "11月21日 週六 14:30",

      "notif.group": "家人群組 (5)",
      "notif.from": "來自 家裡電腦 · 剛剛",
      "notif.text": "老媽：海邊拍的全家福原圖發群組吧？",
      "drag.file": "海邊全家福_原圖.jpg",

      "pill.local": "目前電腦",
      "pill.from_home": "來自 家裡電腦",
      "pill.from_office": "來自 公司電腦",

      "notes.label": "備忘錄",
      "notes.title": "備忘錄",
      "notes.sub_left": "iCloud · 個人備忘",
      "notes.sub_right": "已同步",
      "notes.date": "2026年11月21日 14:22",
      "notes.todo_title": "週末收尾清單",
      "notes.t1": "整理下週例會簡報大綱",
      "notes.t2": "核對公司電腦裡的 11 月報銷單",
      "notes.t3": "把全家福原圖傳到家人群組",
      "notes.callout": "小提示：照片在公司電腦備份碟裡，直接從右邊視窗拖進中間聊天室就能傳送。",

      "ouu.win_title": "OpenUU — 遠端控制",
      "ouu.brand_title": "連線遠端電腦",
      "ouu.brand_sub": "輸入對方電腦上的 9 位數字與密碼",
      "ouu.code_label": "裝置代碼（家裡電腦）",
      "ouu.code_ph": "例如 520 888 881",
      "demo.code": "520 888 881",
      "ouu.pwd_label": "存取密碼（首次配對後自動記住）",
      "ouu.pwd_ph": "輸入存取密碼",
      "ouu.connect_btn": "連線裝置",
      "ouu.connecting_btn": "正在連線家裡電腦…",
      "ouu.foot_tip": "支援單獨拉出某個軟體視窗，也可進入全螢幕桌面",
      "ouu.connected_banner": "● 已連上：家裡電腦 (Mac mini)",
      "ouu.connected_rtt": "直連 · 9 ms",
      "ouu.picker_hint": "不用開整塊桌面，點選要拉過來的視窗：",
      "ouu.app_wx_ico": "L",
      "ouu.app_wx": "LINE",
      "ouu.app_running": "執行中 · 應用視窗",
      "ouu.pull_window": "單獨拉出視窗",
      "ouu.app_safari_ico": "瀏",
      "ouu.app_safari": "Safari 瀏覽器",
      "ouu.pull_short": "單獨拉出",
      "ouu.app_desk_ico": "桌",
      "ouu.app_desk": "全螢幕遠端桌面",
      "ouu.app_desk_sub": "顯示完整遠端螢幕",
      "ouu.enter_desk": "進入桌面",

      "wx.label": "LINE — 家裡電腦",
      "wx.title": "LINE",
      "wx.search": "搜尋",
      "wx.ava_fam": "家",
      "wx.conv_fam": "一家人 (5)",
      "wx.preview_init": "老媽: 原圖傳群組",
      "wx.preview_img": "我: [圖片]",
      "wx.preview_sent": "我: 剛直接拖進群組啦",
      "wx.ava_prop": "管",
      "wx.conv_prop": "管理員小李",
      "wx.sub_prop": "包裹放櫃檯囉",
      "wx.ava_ft": "傳",
      "wx.conv_ft": "檔案傳輸助手",
      "wx.sub_ft": "[圖片]",
      "wx.header_fam": "相親相愛一家人 (5)",
      "wx.ava_mom": "媽",
      "wx.msg_mom": "上次去海邊拍的全家福原圖存哪啦？傳群組我洗一張放客廳～",
      "wx.ava_me": "我",
      "wx.photo_art": "海邊全家福",
      "wx.photo_name": "原圖.jpg",
      "wx.photo_meta": "6.8 MB · 已傳送",
      "wx.msg_me": "剛直接拖進群組啦，原圖超清楚！",
      "wx.drop_mask": "放開即可傳送至「家裡電腦 · LINE」",
      "wx.typing": "直接用目前電腦輸入法打字…",
      "wx.send": "傳送",

      "finder.label": "Finder — 公司電腦",
      "finder.title": "資料與相簿備份",
      "finder.fav": "喜好項目",
      "finder.desktop": "桌面",
      "finder.downloads": "下載項目",
      "finder.backup": "備份碟",
      "finder.locations": "位置",
      "finder.office_pc": "公司電腦",
      "finder.col_name": "名稱",
      "finder.col_size": "大小",
      "finder.f1": "海邊全家福_原圖.jpg",
      "finder.f2": "11月費用報銷單.xlsx",
      "finder.f3": "年度品牌方案終稿.pdf",
      "finder.f4": "週一簡報投影片.key",
      "finder.foot_left": "共 4 項 · 可直接跨視窗拖曳",
      "finder.foot_right": "可用 412 GB",

      "legacy.active_name": "傳統遠端桌面用戶端",
      "legacy.notes_title": "備忘錄（被大黑框遮擋）",
      "legacy.notes_desc": "想一邊看手邊清單、一邊操作遠端電腦？傳統遠端軟體一個大視窗直接蓋住大半個螢幕，只能來回縮小切換。",
      "legacy.viewer_bar": "傳統遠端桌面 — 正在控制：家裡電腦 (3840×2160 縮至 52%)",
      "legacy.viewer_limit": "● 非會員標清限速",
      "legacy.strip_fit": "符合視窗 (52%)",
      "legacy.strip_qual": "畫質：流暢 (受限)",
      "legacy.strip_nested": "整屏桌面套桌面",
      "legacy.menubar": " LINE 檔案 編輯 視窗（第二層遠端選單列）",
      "legacy.tiny1_bar": "家人群組 (5) — 畫面縮小字發虛",
      "legacy.tiny1_msg": "老媽：上次去海邊拍的全家福原圖存哪啦？傳群組我洗一張…",
      "legacy.tiny1_hint": "（整塊 4K 螢幕擠在小窗裡，字小看不清）",
      "legacy.tiny2_bar": "遠端桌面雜亂視窗",
      "legacy.tiny2_msg": "所有沒用的背景視窗和桌面圖示全被一起傳過來，無法只拉出單個軟體，也沒法同時把公司電腦的檔案直接拖進來。",
      "legacy.second_dock_title": "第二層遠端 Dock",
      "legacy.toast_0": "整塊 4K 大螢幕縮成 52%，小字模糊看不清",
      "legacy.toast_1": "上下兩排 Dock 疊在一起，極易誤點",
      "legacy.toast_2": "大黑框擋住手邊軟體，也沒法跨兩台電腦拖曳檔案",

      "dock.aria": "底部 Dock 示範",
      "dock.notes": "本機：備忘錄",
      "dock.wx": "來自家裡電腦：LINE",
      "dock.files": "來自公司電腦：Finder",

      "why.h2": "用起來就像自己的電腦一樣自然",
      "why.sub": "不需要懂任何網路知識，裝好就能連，所有貼心細節都替你想好了。",
      "why.c1_h3": "只拉你要用的那個視窗",
      "why.c1_p": "不用在公司電腦登入私人聊天帳號，也不用把整塊遠端螢幕縮成小框。無論遠端是 Mac 還是 Windows，需要哪個軟體就單獨拉哪個過來，底下 Dock 或工作列還會同步獨立圖示與未讀紅點。",
      "why.c2_h3": "真免費，不限畫質不限速",
      "why.c2_p": "沒有「開會員才給高畫質流暢畫面」的付費牆，也沒有彈窗廣告。無論在同一個房間連 Wi-Fi，還是跨城市遠端連線，都會自動走最快路線，畫面清晰跟手。",
      "why.c3_h3": "聲音剪貼簿互通，隱私有保障",
      "why.c3_p": "跨 Mac 與 Windows 複製文字、截圖或拖曳檔案直接互通，自動對應 Ctrl 與 ⌘ 快速鍵，還能同步遠端聲音並讓被控電腦自動靜音。全程端對端加密，外人輸錯密碼自動鎖定。",

      "mob.h3": "出門用手機控電腦，桌前也能用電腦直接控 Android 手機",
      "mob.desc": "在路上拿 iPhone、iPad 或 Android 隨時連回 Mac / Windows 處理急事；坐在電腦前，也能把 Android 手機畫面直接拉成桌面上的獨立直立視窗，免 Root 點擊滑動與回訊息。",
      "mob.p1": "<strong>Android 免 Root 被控上線：</strong>開啟無障礙與錄影後，電腦滑鼠點擊拖曳、滾輪捲動、本機輸入法打字與內錄聲音同步全部可用",
      "mob.p2": "<strong>手機控電腦超順手：</strong>橫向自動無黑邊鋪滿，像瀏覽器分頁一樣切換多個電腦視窗，右鍵浮層選單原位可點",
      "mob.p3": "<strong>應用直達與檔案互傳：</strong>電腦端可一鍵啟動手機已安裝 App，手機相簿與電腦檔案、雙向剪貼簿隨時互傳",
      "mob.pad_aria": "手機與平板橫向操控示意",
      "mob.tab1": "公司方案.docx",
      "mob.tab2": "聊天視窗",
      "mob.online": "● 已連線",
      "mob.gest_title": "專為觸控螢幕最佳化的順手手勢",
      "mob.gest_desc": "既可以直接用手指點螢幕，也可以切換成筆電一樣的「虛擬觸控板」精細移動游標。",
      "mob.g1": "雙指輕點 = 滑鼠右鍵",
      "mob.g2": "雙指捏合 = 放大看清小字",
      "mob.g3": "長按拖曳 = 拖檔案 / 選文字",
      "mob.g4": "三指輕點 = 呼出系統鍵盤",

      "how.h2": "怎麼用？三步就連上",
      "how.sub": "不用註冊繁瑣帳號，兩台裝置裝好軟體就能直接配對。",
      "how.s1_h3": "在被控裝置上開啟「允許控制」",
      "how.s1_p": "在你想遠端存取的那台 Mac、Windows 電腦或 Android 手機上開啟 OpenUU，點一下開啟被控，螢幕上會自動顯示本機的 <strong>9 位數字代碼</strong>與存取密碼。",
      "how.s2_h3": "在另一台裝置上輸入代碼",
      "how.s2_p": "開啟你手邊的另一台 Windows、Mac、手機或平板：如果連著同一個 Wi-Fi，直接點清單裡出現的電腦名稱；如果出門在外，輸入那 9 位數字與密碼即可。",
      "how.s3_h3": "挑選視窗或進入桌面",
      "how.s3_p": "連上之後，想單獨拉哪個軟體出來用就點哪個，也可以一鍵進入完整桌面。第一次連過後會自動存好，以後點一下直接秒連。",

      "dl.h2": "免費下載 OpenUU",
      "dl.sub_prefix": "系統已自動為你標出適合目前裝置的安裝檔（最新版本 ",
      "dl.sub_suffix": "，四端均內建 10 種語言）。",
      "dl.rec": "適合目前裝置",
      "dl.mac_title": "Mac 電腦版",
      "dl.mac_desc": "既能控制別的 Mac / Windows 電腦，也能讓別的裝置連回來。適合 M1 / M2 / M3 / M4 系列晶片蘋果電腦（macOS 14 以上）。",
      "dl.mac_btn": "下載 Mac 版 (.dmg)",
      "dl.win_title": "Windows 電腦版",
      "dl.win_desc": "既能控制別的 Mac / Windows 電腦，也能讓別的裝置連回來。同時提供標準安裝版與免安裝可攜版，適合 Windows 10 / 11（64 位元）。",
      "dl.win_btn": "下載安裝版 (.exe)",
      "dl.win_zip": "免安裝可攜版 (.zip) ›",
      "dl.and_title": "Android 手機 / 平板",
      "dl.and_desc": "雙向全能：既能遠控電腦與手機，也能開啟「基礎全螢幕」或「多視窗增強模式」，在電腦上同時拉出多個獨立手機 App 與雙開分身視窗（Android 8.0+）。",
      "dl.and_btn": "下載 Android 版 (.apk)",
      "dl.ios_title": "iPhone / iPad",
      "dl.ios_desc": "用 iPhone 或 iPad 遠端控制你的 Mac 或 Windows 電腦。暫未上架 App Store，提供安裝檔供 AltStore / SideStore 等工具側載安裝。",
      "dl.ios_btn": "下載安裝檔 (.ipa)",
      "dl.sub_q": "需要查看歷史版本、SHA-256 校驗值或自行編譯？",
      "dl.sub_rel": "GitHub Releases 全部版本 ›",
      "dl.sub_src": "查看開源程式碼 ›",

      "faq.q1": "Mac / Windows 第一次開啟跳出系統安全提醒怎麼辦？",
      "faq.a1_intro": '這是因為 OpenUU 是個人免費開源作品（<a href="https://github.com/onekb/OpenUU" target="_blank" rel="noopener noreferrer" class="inline-link">全部原始碼在 GitHub 公開可查</a>），暫時沒有每年付費購買蘋果或微軟的商業企業簽章憑證，屬於系統的正常首次提醒，軟體本身完全安全。<br /><strong>Windows 電腦：</strong>雙擊執行安裝版 <code>OpenUU-*-Setup.exe</code>（或解壓縮可攜版雙擊 <code>OpenUU.exe</code>），若跳出藍色 SmartScreen 視窗，點擊<strong>「其他資訊」→「仍要執行」</strong>即可直接開啟（無需安裝額外相依元件；如需遠控以管理員權限執行的視窗，可在設定內一鍵以管理員身分重啟）。<br /><strong>Mac 電腦（方式一）：</strong>在彈窗點「完成」，然後開啟 Mac 的<strong>「系統設定 → 隱私權與安全性」</strong>，滑到最底部點一下<strong>「強制打開」</strong>即可。<br /><strong>Mac 電腦（方式二，最快）：</strong>把 OpenUU 拖進「應用程式」資料夾後，開啟「終端機」貼上底下這行指令按 Enter，就能直接開啟：',
      "faq.copy_cmd": "複製指令",
      "faq.copied": "已複製",
      "faq.q2": "Android 手機怎麼開啟被控？能不能把多個手機 App 和分身拉成獨立視窗？",
      "faq.a2": "OpenUU Android 被控端支援<strong>雙模式</strong>，無需連接電腦傳輸線，也無需安裝額外輔助工具：<br /><strong>模式一 · 基礎全螢幕模式（零設定即開即用）：</strong>開啟「OpenUU 遠端觸控服務」後點擊「開啟被控」，系統會自動鎖定整塊螢幕分享，適合直接在電腦上檢視並操控整台手機畫面。<br /><strong>模式二 · 多視窗增強模式（推薦）：</strong>在首頁切換至「多視窗增強模式」，依提示透過 Android 11+ 本機「無線偵錯」在下拉通知欄填入一次 6 位配對碼即可啟用（重開機前持續有效，已 Root 裝置可一鍵啟用）。啟用後無需錄影彈窗與無障礙授權，即可在 Mac / Windows 桌面上<strong>同時把多個手機 App 拉成互不干擾的獨立視窗並發運行</strong>，並自動將主程式與分身拆分為獨立圖示直開。",
      "faq.q3": "真的完全免費嗎？以後會不會限速或收費？",
      "faq.a3": '完全免費，沒有 VIP 會員分級，也不會人為限制你的畫面清晰度與幀率。只要兩台裝置網路條件允許，軟體會自動讓它們點對點直連傳輸，把家裡寬頻跑滿。而且全部原始碼都在 <a href="https://github.com/onekb/OpenUU" target="_blank" rel="noopener noreferrer" class="inline-link">GitHub 公開</a>，任何人都可以監督。',
      "faq.q4": "遠端連線安全嗎？別人會不會猜中我的 9 位數字連進來？",
      "faq.a4": "非常安全。除了 9 位數字代碼外，必須同時輸入你電腦上的存取密碼才能發起連線；若有人連續輸錯密碼，系統會自動暫時封鎖嘗試。並且所有畫面與操作都經過端對端加密，中間任何伺服器都無法窺視你的螢幕內容。",
      "faq.q5": "進階選項：我想自己架設專屬私有伺服器，或查看開源程式碼？",
      "faq.a5_intro": 'OpenUU 預設裝好就能直接跨網使用，一般使用者無需任何額外設定。如果你是技術愛好者、或公司內部希望 100% 私有化部署，可以查看 <a href="https://github.com/onekb/OpenUU" target="_blank" rel="noopener noreferrer" class="inline-link">GitHub 開源倉庫</a>，或直接複製下方提示詞交給 AI 助手全自動部署：',
      "faq.copy_prompt": "複製一鍵部署提示詞",

      "oss.title": "開源不易，去 GitHub 點顆 Star 支持一下？",
      "oss.desc": "OpenUU 完全免費開源、無廣告無套路，現已完整支援 Mac、Windows、iPhone / iPad 與 Android 全平台互控及 10 種語言。歡迎前往 GitHub 查看原始碼、點顆 Star 支持持續迭代，或在 Issues 交流回饋。",
      "oss.star_btn": "前往 GitHub 點 Star",
      "oss.issue_btn": "提建議 / 回報問題",

      "footer.tagline": "OpenUU · 免費開源的遠端控制工具",
      "footer.gh": "開源主頁 (GitHub)",
      "footer.releases": "歷史版本下載",
      "footer.issues": "意見回饋",
      "footer.health": "連線服務狀態",
      "footer.health_ok": "連線服務運作正常 ({ms}ms)",

      "self_host_prompt": `請幫我部署一套私有的 OpenUU 跨網尋址（Coord）與打洞中繼（Relay）伺服器。
開源倉庫網址：https://github.com/onekb/OpenUU （請先拉取或閱讀倉庫下的 deploy/ 目錄與 README.md）。

部署需求：
1. 雲端伺服器方案請參考 \`deploy/docker-compose.yml\`、\`deploy/Dockerfile.coord\` 與 \`deploy/Caddyfile\`；零暴露公網 IP 方案請參考 \`deploy/cloudflare-worker\` 與 \`deploy/cloudflare-relay-worker\`（Cloudflare Workers + D1 + Tunnel）。
2. 先向我確認伺服器 SSH 資訊與解析好的 Coord / Relay 子網域（或是否採用純 IP 自簽憑證 / Cloudflare 方案）。
3. 自動完成容器建置啟動、HTTPS 憑證簽發、連接埠放行（TCP 80/443，UDP 443/3478/7842）及中繼驗證 Bearer Token 設定，並驗證 \`/health\` 介面回傳正常。
4. 部署完成後，直接輸出需要填入 OpenUU「網路與日誌」頁面的三項設定：裝置碼尋址 (Coord URL)、打洞與中繼 (Relay URL)、中繼驗證 Token。`
    },

    "en": {
      "html.lang": "en",
      "page.title": "OpenUU — Pull any app from another computer straight to your screen",
      "page.desc": "OpenUU is a free, open-source remote control tool. Beyond full remote desktop, pull individual app windows from your home or office Mac/PC side by side on your screen, or control Android phones root-free across macOS, Windows, Android, and iOS.",
      "og.title": "OpenUU — Pull apps from another computer or phone straight to your desk",
      "og.desc": "Free, open-source remote control: stream individual app windows from remote Macs & PCs seamlessly onto your desktop, or mirror and control Android devices root-free across macOS, Windows, Android, and iOS.",

      "nav.aria": "Navigation",
      "nav.why": "Features",
      "nav.how": "How It Works",
      "nav.download": "Download",
      "nav.faq": "FAQ",
      "nav.gh_aria": "View OpenUU on GitHub",
      "nav.download_btn": "Download",
      "lang.aria": "Switch language",
      "lang.label": "English",
      "lang.short": "EN",

      "hero.oss_pill": "100% Free & Open Source · View on GitHub ›",
      "hero.h1": "Pull any app from another computer<br />straight onto your screen.",
      "hero.sub": "Free, effortless remote control. Go beyond shrinking a full desktop — pull just the <strong>single app window</strong> you need (chat, Finder, browser) from home or office side by side, or open your <strong>Android phone</strong> as crisp standalone windows right on your desktop.",
      "hero.dl.macos": "Download for Mac",
      "hero.dl.windows": "Download for Windows",
      "hero.dl.android": "Download for Android",
      "hero.dl.ios": "Download for iOS / iPadOS",
      "hero.more.desktop": "All platforms & mobile apps ›",
      "hero.more.mobile": "View Mac & Windows desktop apps ›",
      "hero.r1": "Mac · Windows · iOS · Android",
      "hero.r2": "Free, no speed caps",
      "hero.r3": "10 Languages Built-In",
      "hero.ver_prefix": "Latest ",

      "stage.tablist_aria": "Interactive comparison",
      "stage.mode_single": "OpenUU Seamless Windows",
      "stage.mode_single_extra": " (Live Demo)",
      "stage.mode_legacy": "Traditional Remote Desktop",
      "stage.mode_legacy_extra": " (Compare)",
      "stage.s0": "1. Enter 9-digit code in OpenUU",
      "stage.s1": "2. Pull out WhatsApp as its own window",
      "stage.s2": "3. Drag photo directly from Office Mac",
      "stage.s3": "4. Check off local to-do",
      "stage.l0": "1. 4K screen squeezed to 52%, blurry text",
      "stage.l1": "2. Double overlapping Docks, easy misclicks",
      "stage.l2": "3. Huge black frame covers local apps",

      "mac.menu_file": "File",
      "mac.menu_edit": "Edit",
      "mac.menu_view": "View",
      "mac.menu_window": "Window",
      "mac.menu_help": "Help",
      "mac.connected_1": "OpenUU · 1 host",
      "mac.connected_2": "OpenUU · 2 hosts",
      "mac.clock": "Sat Nov 21  14:30",

      "notif.group": "Family Chat (5)",
      "notif.from": "From Home Mac · now",
      "notif.text": "Mom: Can you send the original beach family photo?",
      "drag.file": "Beach_Family_Original.jpg",

      "pill.local": "This Mac",
      "pill.from_home": "From Home Mac",
      "pill.from_office": "From Office Mac",

      "notes.label": "Notes",
      "notes.title": "Notes",
      "notes.sub_left": "iCloud · Personal",
      "notes.sub_right": "Synced",
      "notes.date": "Nov 21, 2026 at 14:22",
      "notes.todo_title": "Weekend Checklist",
      "notes.t1": "Draft Monday standup outline",
      "notes.t2": "Review Nov expense sheet on Office Mac",
      "notes.t3": "Send original beach photo to Family Chat",
      "notes.callout": "Tip: The photo is on your Office Mac backup drive — just drag it straight into Home Mac's chat window.",

      "ouu.win_title": "OpenUU — Remote Control",
      "ouu.brand_title": "Connect to Remote PC",
      "ouu.brand_sub": "Enter the 9-digit device code & PIN",
      "ouu.code_label": "Device Code (Home Mac)",
      "ouu.code_ph": "e.g. 404 418 200",
      "demo.code": "404 418 200",
      "ouu.pwd_label": "Access PIN (remembered after pairing)",
      "ouu.pwd_ph": "Enter access PIN",
      "ouu.connect_btn": "Connect",
      "ouu.connecting_btn": "Connecting to Home Mac…",
      "ouu.foot_tip": "Pull out individual app windows or open the full desktop",
      "ouu.connected_banner": "● Connected: Home Mac (Mac mini)",
      "ouu.connected_rtt": "Direct · 9 ms",
      "ouu.picker_hint": "Skip the full desktop — pick just the window you need:",
      "ouu.app_wx_ico": "W",
      "ouu.app_wx": "WhatsApp",
      "ouu.app_running": "Running · App Window",
      "ouu.pull_window": "Pull Window",
      "ouu.app_safari_ico": "S",
      "ouu.app_safari": "Safari",
      "ouu.pull_short": "Pull Out",
      "ouu.app_desk_ico": "D",
      "ouu.app_desk": "Full Remote Desktop",
      "ouu.app_desk_sub": "View complete remote screen",
      "ouu.enter_desk": "Open Desktop",

      "wx.label": "WhatsApp — Home Mac",
      "wx.title": "WhatsApp",
      "wx.search": "Search",
      "wx.ava_fam": "F",
      "wx.conv_fam": "Family (5)",
      "wx.preview_init": "Mom: Send the original",
      "wx.preview_img": "Me: [Photo]",
      "wx.preview_sent": "Me: Dropped it straight in!",
      "wx.ava_prop": "P",
      "wx.conv_prop": "Front Desk",
      "wx.sub_prop": "Parcel arrived at lobby",
      "wx.ava_ft": "T",
      "wx.conv_ft": "File Transfer",
      "wx.sub_ft": "[Photo]",
      "wx.header_fam": "Family Group (5)",
      "wx.ava_mom": "M",
      "wx.msg_mom": "Where's the original beach family photo? Send it over so I can print a copy!",
      "wx.ava_me": "Me",
      "wx.photo_art": "Beach Family Photo",
      "wx.photo_name": "Original.jpg",
      "wx.photo_meta": "6.8 MB · Sent",
      "wx.msg_me": "Just dragged it straight in — full resolution!",
      "wx.drop_mask": "Drop to send to Home Mac · WhatsApp",
      "wx.typing": "Type using your local IME…",
      "wx.send": "Send",

      "finder.label": "Finder — Office Mac",
      "finder.title": "Photos & Backups",
      "finder.fav": "Favorites",
      "finder.desktop": "Desktop",
      "finder.downloads": "Downloads",
      "finder.backup": "Backup",
      "finder.locations": "Locations",
      "finder.office_pc": "Office Mac",
      "finder.col_name": "Name",
      "finder.col_size": "Size",
      "finder.f1": "Beach_Family_Original.jpg",
      "finder.f2": "Nov_Expenses.xlsx",
      "finder.f3": "Brand_Deck_Final.pdf",
      "finder.f4": "Monday_Standup.key",
      "finder.foot_left": "4 items · Cross-window drag ready",
      "finder.foot_right": "412 GB free",

      "legacy.active_name": "Legacy Remote Desktop",
      "legacy.notes_title": "Notes (Covered by Viewer)",
      "legacy.notes_desc": "Want to check your local notes while controlling a remote Mac? Traditional remote tools swallow your whole screen and force constant Alt-Tabbing.",
      "legacy.viewer_bar": "Legacy Viewer — Home Mac (3840×2160 scaled to 52%)",
      "legacy.viewer_limit": "● Free Tier SD Capped",
      "legacy.strip_fit": "Fit Window (52%)",
      "legacy.strip_qual": "Quality: Low (Capped)",
      "legacy.strip_nested": "Desktop-in-Desktop",
      "legacy.menubar": " WhatsApp File Edit Window (Nested remote menu bar)",
      "legacy.tiny1_bar": "Family Group (5) — Tiny & blurry",
      "legacy.tiny1_msg": "Mom: Where's the original beach family photo? Send it over…",
      "legacy.tiny1_hint": "(Full 4K screen crammed into a small box)",
      "legacy.tiny2_bar": "Cluttered Remote Desktop",
      "legacy.tiny2_msg": "Every background window and desktop icon comes along. You can't extract one app or drag files directly from a second computer.",
      "legacy.second_dock_title": "Nested remote Dock",
      "legacy.toast_0": "Entire 4K display scaled down to 52% — tiny blurry text",
      "legacy.toast_1": "Two stacked Docks right on top of each other",
      "legacy.toast_2": "Giant black frame blocks local apps & cross-host file drag",

      "dock.aria": "Dock preview",
      "dock.notes": "Local: Notes",
      "dock.wx": "From Home Mac: WhatsApp",
      "dock.files": "From Office Mac: Finder",

      "why.h2": "Feels just like working on your own machine",
      "why.sub": "Zero networking setup. Install, enter a 9-digit code, and every detail works out of the box.",
      "why.c1_h3": "Pull only the window you need",
      "why.c1_p": "No need to sign into personal chats on a work machine or shrink an entire remote monitor. Pull single windows from Mac or Windows hosts — each appears with its own Dock/Taskbar icon and unread badge.",
      "why.c2_h3": "Truly free. No paywalls or caps.",
      "why.c2_p": "No VIP tiers locking crisp resolution or frame rate, and zero ads. Whether on local Wi-Fi or across cities, OpenUU automatically picks the fastest direct P2P or encrypted relay path.",
      "why.c3_h3": "Audio, clipboard & privacy built in",
      "why.c3_p": "Copy text, screenshots, or drag files seamlessly across Mac and Windows with smart Ctrl ↔ ⌘ shortcut mapping, synced remote audio with host auto-mute, end-to-end encryption, and brute-force PIN lockout.",

      "mob.h3": "Control PCs from your phone — or run Android apps right on your desktop",
      "mob.desc": "Jump back into your Mac or Windows PC from iPhone, iPad, or Android anywhere. At your desk, pull Android apps onto your computer as crisp standalone portrait windows — no root required.",
      "mob.p1": "<strong>Root-free Android Host:</strong> Stream full screen or concurrent multi-app windows with mouse click/drag, scroll wheel, local IME typing, and internal audio.",
      "mob.p2": "<strong>Effortless mobile control:</strong> Edge-to-edge landscape view, browser-like window tabs, native right-click menus, and adjustable quality presets.",
      "mob.p3": "<strong>Direct app launch & file transfer:</strong> Launch installed phone apps straight from your desktop and share files or clipboard both ways.",
      "mob.pad_aria": "Mobile & tablet landscape control preview",
      "mob.tab1": "Q4_Plan.docx",
      "mob.tab2": "Chat Window",
      "mob.online": "● Connected",
      "mob.gest_title": "Touch gestures built for real work",
      "mob.gest_desc": "Tap directly on the screen or switch to a laptop-style Virtual Trackpad for pixel-accurate cursor control.",
      "mob.g1": "2-finger tap = Right-click",
      "mob.g2": "Pinch = Zoom crisp text",
      "mob.g3": "Hold & drag = Select / Drag file",
      "mob.g4": "3-finger tap = System keyboard",

      "how.h2": "Connect in three simple steps",
      "how.sub": "No account registration required. Install on both devices and pair directly.",
      "how.s1_h3": "Enable \"Allow Control\" on the host",
      "how.s1_p": "Open OpenUU on the Mac, Windows PC, or Android device you want to reach and tap Start Host. It shows your <strong>9-digit device code</strong> and access PIN.",
      "how.s2_h3": "Enter the code on your controller",
      "how.s2_p": "On your other Mac, PC, phone, or tablet: tap the discovered host directly on the same Wi-Fi, or enter the 9-digit code and PIN from anywhere.",
      "how.s3_h3": "Pick an app window or full desktop",
      "how.s3_p": "Pull out just the app you need or open the full remote desktop. Devices are saved after first pairing for 1-click reconnects.",

      "dl.h2": "Download OpenUU Free",
      "dl.sub_prefix": "Recommended installer for your device is highlighted below (latest ",
      "dl.sub_suffix": " — 10 languages built into all 4 clients).",
      "dl.rec": "Recommended",
      "dl.mac_title": "macOS",
      "dl.mac_desc": "Both controller and host. Built for Apple Silicon Macs (M1 / M2 / M3 / M4, macOS 14+).",
      "dl.mac_btn": "Download for Mac (.dmg)",
      "dl.win_title": "Windows",
      "dl.win_desc": "Both controller and host. Available as a standard installer or portable zip for Windows 10 / 11 (64-bit).",
      "dl.win_btn": "Download Installer (.exe)",
      "dl.win_zip": "Portable version (.zip) ›",
      "dl.and_title": "Android Phone / Tablet",
      "dl.and_desc": "Two-way powerhouse: control desktops or host in Basic Full-Screen or Enhanced Multi-Window mode with standalone app & dual-app windows (Android 8.0+).",
      "dl.and_btn": "Download Android (.apk)",
      "dl.ios_title": "iPhone / iPad",
      "dl.ios_desc": "Control your Mac or Windows PC from iPhone or iPad. Provided as an unsigned .ipa for AltStore / SideStore / Sideloadly.",
      "dl.ios_btn": "Download Package (.ipa)",
      "dl.sub_q": "Looking for older releases, SHA-256 checksums, or building from source?",
      "dl.sub_rel": "All GitHub Releases ›",
      "dl.sub_src": "Browse Source Code ›",

      "faq.q1": "Why does macOS or Windows show a security prompt on first launch?",
      "faq.a1_intro": 'OpenUU is an independent free open-source project (<a href="https://github.com/onekb/OpenUU" target="_blank" rel="noopener noreferrer" class="inline-link">full source code on GitHub</a>) without paid Apple/Microsoft commercial code-signing certificates yet. This first-run OS warning is completely normal.<br /><strong>Windows:</strong> Run <code>OpenUU-*-Setup.exe</code> (or extract and run <code>OpenUU.exe</code>). If Windows SmartScreen appears, click <strong>"More info" → "Run anyway"</strong>. (To control elevated admin windows, click "Restart as Admin" inside Settings.)<br /><strong>macOS (Option 1):</strong> Click "Done" on the prompt, then open <strong>System Settings → Privacy &amp; Security</strong> and click <strong>"Open Anyway"</strong> at the bottom.<br /><strong>macOS (Option 2, fastest):</strong> Drag OpenUU into Applications, open Terminal, and run:',
      "faq.copy_cmd": "Copy Command",
      "faq.copied": "Copied",
      "faq.q2": "How does Android Host work? Can I pull multiple phone apps as separate desktop windows?",
      "faq.a2": "OpenUU Android Host offers <strong>two modes</strong> with no USB cable or external helper app needed:<br /><strong>Mode 1 · Basic Full-Screen (Zero Setup):</strong> Enable OpenUU Accessibility Service and tap Start Host to view and control your entire phone screen directly from your Mac or PC.<br /><strong>Mode 2 · Enhanced Multi-Window (Recommended):</strong> Switch to Enhanced Multi-Window on the Host tab and pair once via Android 11+ Wireless Debugging (persists until reboot; 1-tap on rooted devices). Once active, launch <strong>multiple Android apps simultaneously as independent desktop windows</strong> — including dual-app clones separated cleanly as their own icons.",
      "faq.q3": "Is OpenUU really 100% free? Will there be paywalls or speed limits?",
      "faq.a3": 'Yes — completely free, no VIP tiers, and zero artificial caps on resolution or FPS. Whenever network conditions allow, devices connect peer-to-peer at full line speed, and the entire codebase is <a href="https://github.com/onekb/OpenUU" target="_blank" rel="noopener noreferrer" class="inline-link">open source on GitHub</a>.',
      "faq.q4": "Is remote access secure? Could someone guess my 9-digit code?",
      "faq.a4": "Yes. Connecting requires both the 9-digit device code and your access PIN verified via zero-knowledge proof; repeated wrong attempts trigger automatic lockout. All video, audio, clipboard, and input traffic is end-to-end encrypted via QUIC/TLS — relay servers never see your screen.",
      "faq.q5": "Advanced: Can I self-host my own signaling & relay servers?",
      "faq.a5_intro": 'OpenUU works out of the box over the internet with zero setup. If you want 100% private infrastructure for your team or homelab, check the <a href="https://github.com/onekb/OpenUU" target="_blank" rel="noopener noreferrer" class="inline-link">GitHub repository</a> or paste the prompt below into your AI coding assistant for automated deployment:',
      "faq.copy_prompt": "Copy AI Deploy Prompt",

      "oss.title": "Enjoying OpenUU? Give us a Star on GitHub!",
      "oss.desc": "OpenUU is 100% free, open source, and ad-free — supporting Mac, Windows, iPhone / iPad, and Android with 10 languages built in. Star the repo to follow updates or share feedback in Issues.",
      "oss.star_btn": "Star on GitHub",
      "oss.issue_btn": "Feedback / Issues",

      "footer.tagline": "OpenUU · Free Open-Source Remote Control",
      "footer.gh": "GitHub Repository",
      "footer.releases": "All Releases",
      "footer.issues": "Feedback",
      "footer.health": "Service Status",
      "footer.health_ok": "Signaling Online ({ms}ms)",

      "self_host_prompt": `Please help me deploy a private OpenUU WAN Signaling (Coord) and Traversal Relay server.
Repository: https://github.com/onekb/OpenUU (please review the deploy/ directory and README.md first).

Requirements:
1. For VPS deployment, follow \`deploy/docker-compose.yml\`, \`deploy/Dockerfile.coord\`, and \`deploy/Caddyfile\`; for zero-exposed-IP deployment, follow \`deploy/cloudflare-worker\` and \`deploy/cloudflare-relay-worker\` (Cloudflare Workers + D1 + Tunnel).
2. Confirm my server SSH details and DNS records for the Coord / Relay subdomains (or IP self-signed / Cloudflare mode) before making changes.
3. Build and start the services, issue HTTPS certificates, open required ports (TCP 80/443, UDP 443/3478/7842), configure the relay Bearer Token, and verify \`/health\` responds normally.
4. When done, output the three values to paste into OpenUU's "Network & Logs" tab: Signaling (Coord URL), Traversal (Relay URL), and Relay Auth Token.`
    }
  };

  const I18N_ASSET_VER = "20261204-2";
  let currentLang = detectInitialLang();
  const pendingLoads = {};

  async function ensureLangLoaded(lang) {
    if (DICT[lang]) return true;
    if (pendingLoads[lang]) return pendingLoads[lang];
    pendingLoads[lang] = fetch(`/i18n/${encodeURIComponent(lang)}.json?v=${I18N_ASSET_VER}`, { cache: "no-cache" })
      .then((resp) => {
        if (!resp.ok) throw new Error(`HTTP ${resp.status}`);
        return resp.json();
      })
      .then((pack) => {
        if (pack && typeof pack === "object") {
          DICT[lang] = pack;
          return true;
        }
        return false;
      })
      .catch(() => false)
      .finally(() => {
        delete pendingLoads[lang];
      });
    return pendingLoads[lang];
  }

  function t(key, vars) {
    const pack = DICT[currentLang] || DICT["en"] || DICT["zh-Hans"];
    let val = pack[key];
    if (val === undefined) val = DICT["en"][key] ?? DICT["zh-Hans"][key] ?? key;
    if (vars && typeof val === "string") {
      Object.entries(vars).forEach(([k, v]) => {
        val = val.replaceAll(`{${k}}`, String(v));
      });
    }
    return val;
  }

  function applyDom(lang) {
    const htmlLang = t("html.lang");
    document.documentElement.lang = htmlLang;
    document.documentElement.dataset.lang = lang;
    document.title = t("page.title");

    const desc = document.querySelector('meta[name="description"]');
    if (desc) desc.setAttribute("content", t("page.desc"));
    const ogTitle = document.querySelector('meta[property="og:title"]');
    if (ogTitle) ogTitle.setAttribute("content", t("og.title"));
    const ogDesc = document.querySelector('meta[property="og:description"]');
    if (ogDesc) ogDesc.setAttribute("content", t("og.desc"));

    document.querySelectorAll("[data-i18n]").forEach((el) => {
      const k = el.getAttribute("data-i18n");
      if (k) el.textContent = t(k);
    });
    document.querySelectorAll("[data-i18n-html]").forEach((el) => {
      const k = el.getAttribute("data-i18n-html");
      if (k) el.innerHTML = t(k);
    });
    document.querySelectorAll("[data-i18n-title]").forEach((el) => {
      const k = el.getAttribute("data-i18n-title");
      if (k) el.setAttribute("title", t(k));
    });
    document.querySelectorAll("[data-i18n-aria]").forEach((el) => {
      const k = el.getAttribute("data-i18n-aria");
      if (k) el.setAttribute("aria-label", t(k));
    });
    document.querySelectorAll("[data-i18n-label]").forEach((el) => {
      const k = el.getAttribute("data-i18n-label");
      if (k) el.setAttribute("data-label", t(k));
    });

    const curFull = document.getElementById("lang-current-label");
    if (curFull) curFull.textContent = t("lang.label");
    const curShort = document.getElementById("lang-current-short");
    if (curShort) curShort.textContent = t("lang.short");

    document.querySelectorAll("[data-lang-opt]").forEach((btn) => {
      const active = btn.getAttribute("data-lang-opt") === lang;
      btn.classList.toggle("active", active);
      btn.setAttribute("aria-checked", active ? "true" : "false");
    });
  }

  async function setLang(raw, persist = true) {
    const next = normalizeLang(raw) || "zh-Hans";
    if (!DICT[next]) {
      const ok = await ensureLangLoaded(next);
      if (!ok) {
        currentLang = "en";
        applyDom("en");
        window.dispatchEvent(new CustomEvent("openuu:langchange", { detail: { lang: "en" } }));
        return;
      }
    }
    currentLang = next;
    if (persist) {
      try {
        window.localStorage.setItem(STORAGE_KEY, next);
      } catch {}
    }
    applyDom(next);
    window.dispatchEvent(new CustomEvent("openuu:langchange", { detail: { lang: next } }));
  }

  function initSwitcher() {
    const wrap = document.getElementById("lang-switch");
    const toggle = document.getElementById("lang-toggle");
    const menu = document.getElementById("lang-menu");
    if (!wrap || !toggle || !menu) return;

    function closeMenu() {
      menu.hidden = true;
      toggle.setAttribute("aria-expanded", "false");
    }

    toggle.addEventListener("click", (e) => {
      e.stopPropagation();
      const willOpen = menu.hidden;
      menu.hidden = !willOpen;
      toggle.setAttribute("aria-expanded", willOpen ? "true" : "false");
    });

    menu.querySelectorAll("[data-lang-opt]").forEach((btn) => {
      btn.addEventListener("click", (e) => {
        e.stopPropagation();
        const code = btn.getAttribute("data-lang-opt");
        if (code) setLang(code, true);
        closeMenu();
      });
    });

    document.addEventListener("click", (e) => {
      if (!menu.hidden && !wrap.contains(e.target)) closeMenu();
    });
    document.addEventListener("keydown", (e) => {
      if (e.key === "Escape" && !menu.hidden) closeMenu();
    });
  }

  window.OpenUUI18n = {
    SUPPORTED,
    t,
    getLang: () => currentLang,
    setLang,
    init: () => {
      initSwitcher();
      if (DICT[currentLang]) {
        applyDom(currentLang);
      } else {
        const target = currentLang;
        currentLang = "en";
        applyDom("en");
        setLang(target, false);
      }
    }
  };
})();
