import { api, fail, id, hasSession, requireAccount, resetSession, verify } from "./client.js";
import * as model from "./models.js";
import { t } from "./i18n.js";

const PAGE = 50;
const COMMENT_PAGE = 20;
const LIKED_TTL = 30000;
const LIKED_PAGE_TTL = 5 * 60 * 1000;
const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));
const offsetOf = (value) => Math.max(0, Math.floor(Number(value) || 0));
const currentId = () => host.storage.get("account")?.id || "";
const sessionKey = (userId) => `${userId}:${host.storage.get("sessionEpoch") || 0}`;
const attachAdded = (track, added) => (track && added ? { ...track, added } : track);
// 「我喜欢的音乐」固定是 specialType 5；自己的歌单列表里 creator 就是本人，接口偶尔不返回 creator。
const isLikedPlaylist = (x, userId) => Number(x?.specialType) === 5 && (!userId || !x?.creator?.userId || String(x.creator.userId) === String(userId));
let loginSequence = 0;
let likedPlaylistCache = null;
let likedCache = null;

export async function account() {
  if (!hasSession()) return null;
  try { return await verify(); }
  catch (e) {
    // 网络错误保留会话，只有确实过期时才清掉。
    if (e.code !== "signIn") throw e;
    resetSession();
    return null;
  }
}

export async function signIn() {
  // 生成新二维码时保留原会话；用户取消或网络失败不会登出已有账号。
  const original = host.storage.get("cookies");
  const originalAccount = host.storage.get("account");
  const epoch = host.storage.get("sessionEpoch") || 0;
  const sequence = ++loginSequence;
  const deadline = Date.now() + 8 * 60 * 1000;
  let succeeded = false;
  function current() {
    if (sequence !== loginSequence || (host.storage.get("sessionEpoch") || 0) !== epoch) {
      fail("signIn", "扫码登录已取消，请重新点击登录");
    }
    if (Date.now() >= deadline) fail("signIn", "扫码登录超时，请重新点击登录");
  }
  // 取新码或检查状态的短暂网络失败不能直接结束整个登录流程。
  async function request(path, data, options, qr = "") {
    for (let retry = 0; ; retry++) {
      current();
      try {
        const result = await api(path, data, options);
        current();
        return result;
      } catch (e) {
        current();
        if (!e.retryable || retry >= 2) throw e;
        host.signInPrompt({ qr, text: t("网络暂时不稳定，正在重试…") });
        await sleep(1500 * (retry + 1));
      }
    }
  }
  try {
    // 不限制只能刷新三次；在宿主十分钟时限前主动结束。
    while (Date.now() < deadline) {
      current();
      host.signInPrompt({ text: t("正在获取新的登录二维码…") });
      const keyResult = await request("/api/login/qrcode/unikey", { type: 3 }, { cookies: {}, persist: false });
      const key = keyResult.unikey;
      if (!key) fail("failed", "网易云未返回登录二维码，请稍后重试");
      const qr = `https://music.163.com/login?codekey=${encodeURIComponent(key)}`;
      const created = Date.now();
      host.signInPrompt({ qr, text: t("请用网易云音乐 App 扫码，并在手机上确认登录") });
      // 即使服务端一直返回等待状态，也提前轮换，避免展示已失效的旧码。
      // 次数限制还可应对系统时间被用户向后调整的情况。
      for (let poll = 0; poll < 60 && Date.now() - created < 120000; poll++) {
        await sleep(1800);
        current();
        if (Date.now() - created >= 120000) break;
        const { result, cookies } = await request("/api/login/qrcode/client/login", { key, type: 3 }, {
          cookies: {}, raw: true, persist: false, withCookies: true,
        }, qr);
        switch (Number(result.code)) {
          case 800:
            host.signInPrompt({ text: t("二维码已过期，正在刷新…") });
            poll = 60;
            break;
          case 801:
            host.signInPrompt({ qr, text: t("请用网易云音乐 App 扫码，并在手机上确认登录") });
            break;
          case 802:
            host.signInPrompt({ qr, text: t("已扫码，请在手机上确认登录") });
            break;
          case 803: {
            const result = await verify(cookies, current);
            current();
            succeeded = true;
            return result;
          }
          default:
            fail("failed", "网易云暂时无法完成扫码登录，请先在官方客户端完成安全验证后重试");
        }
      }
    }
    fail("signIn", "扫码登录超时，请重新点击登录");
  } finally {
    // 重新点登录后，旧调用的结果不能清掉新调用的二维码或覆盖其会话。
    if (sequence === loginSequence) host.signInPrompt();
    if (!succeeded && sequence === loginSequence && (host.storage.get("sessionEpoch") || 0) === epoch) {
      host.storage.set("cookies", original ?? null);
      host.storage.set("account", originalAccount ?? null);
    }
  }
}

export function signOut() {
  // 仅退出本插件，避免使用户官方客户端的登录失效。
  loginSequence++;
  likedPlaylistCache = null;
  likedCache = null;
  resetSession();
}

export async function search({ query = "", kind = "tracks", offset = 0 }) {
  if (!query.trim()) return { [kind]: [], more: false };
  const types = { tracks: 1, albums: 10, artists: 100, playlists: 1000 };
  const names = { tracks: "songs", albums: "albums", artists: "artists", playlists: "playlists" };
  const counts = { tracks: "songCount", albums: "albumCount", artists: "artistCount", playlists: "playlistCount" };
  const mappers = { tracks: model.track, albums: model.album, artists: model.artist, playlists: (x) => model.playlist(x, currentId()) };
  if (!types[kind]) fail("unsupported", "不支持这种搜索类型");
  const start = offsetOf(offset);
  const j = await api("/api/cloudsearch/pc", { s: query.trim(), type: types[kind], limit: PAGE, offset: start, total: true });
  const r = j.result || {};
  const items = r[names[kind]] || [];
  // 不把 Array.map 的序号误传成 track 的 privilege 参数。
  const mapped = items.map((x) => mappers[kind](x));
  const total = r[counts[kind]];
  return { [kind]: mapped, more: typeof total === "number" ? start + items.length < total : Boolean(r.hasMore), ...(typeof total === "number" ? { total } : {}) };
}

export async function suggest({ query = "" }) {
  if (!query.trim()) return [];
  const j = await api("/api/search/suggest/web", { s: query.trim() });
  return [...new Set([
    ...(j.result?.songs || []).map((x) => x.name),
    ...(j.result?.artists || []).map((x) => x.name),
    ...(j.result?.albums || []).map((x) => x.name),
  ].filter(Boolean))].slice(0, 10);
}

async function details(ids) {
  if (!ids.length) return [];
  const result = [];
  for (let i = 0; i < ids.length; i += 500) {
    const batch = ids.slice(i, i + 500).map(id);
    const j = await api("/api/v3/song/detail", { c: JSON.stringify(batch.map((value) => ({ id: value }))) });
    const privileges = new Map((j.privileges || []).map((x) => [String(x.id), x]));
    const songs = new Map((j.songs || []).map((x) => [String(x.id), model.track(x, privileges.get(String(x.id)))]));
    for (const value of batch) {
      result.push(songs.get(value) || { id: value, name: t("歌曲暂不可用"), unavailable: true });
    }
  }
  return result;
}

export async function album({ id: value }) {
  const j = await api(`/api/v1/album/${id(value)}`);
  const privileges = new Map((j.privileges || []).map((x) => [String(x.id), x]));
  const album = model.album(j.album);
  return {
    album,
    tracks: (j.songs || []).map((x) => ({ ...model.track(x, privileges.get(String(x.id))), album })),
  };
}

export async function artist({ id: value }) {
  const artistId = id(value);
  const [j, albums] = await Promise.all([
    api(`/api/v1/artist/${artistId}`),
    api(`/api/artist/albums/${artistId}`, { limit: 100, offset: 0, total: true }),
  ]);
  return { artist: model.artist(j.artist), tracks: (j.hotSongs || []).map((x) => model.track(x)), albums: (albums.hotAlbums || []).map(model.album), related: [] };
}

export async function playlist({ id: value }) {
  const j = await api("/api/v6/playlist/detail", { id: id(value), n: 1000, s: 0 });
  if (!j.playlist) fail("unavailable", "歌单不存在，或没有访问权限");
  const p = j.playlist;
  const entries = (p.trackIds || []).map((x) => ({ id: String(x.id), added: model.timestamp(x.at) }));
  if (entries.length > 10000) fail("unsupported", "该歌单超过一万首，暂不支持一次载入，请拆分后再打开");
  const privileges = new Map((j.privileges || []).map((x) => [String(x.id), x]));
  const known = new Map((p.tracks || []).map((x) => [String(x.id), model.track(x, privileges.get(String(x.id)))]));
  const missing = [...new Set(entries.map((x) => x.id).filter((x) => !known.has(x)))];
  for (const track of await details(missing)) known.set(track.id, track);
  const tracks = entries.length
    ? entries.map(({ id: trackId, added }) => attachAdded(known.get(trackId), added))
    : [...known.values()];
  return { ...model.playlist(p, currentId()), station: HEARTBEAT, tracks, trackCount: p.trackCount ?? tracks.length };
}

export async function removeFromPlaylist({ id: value, trackIds = [] }) {
  requireAccount();
  const playlistId = id(value);
  const tracks = [...new Set(trackIds.map(id))];
  if (!tracks.length) return;
  await api("/api/playlist/manipulate/tracks", {
    op: "del",
    pid: playlistId,
    trackIds: JSON.stringify(tracks),
    imme: "true",
  });
}

export async function playlists() {
  const user = requireAccount();
  const key = sessionKey(user.id);
  const result = [];
  // API 最多 1000 条一页；按 more 取完，不能静默丢失后面的歌单。
  for (let offset = 0; offset < 10000; offset += 1000) {
    const j = await api("/api/user/playlist", { uid: user.id, limit: 1000, offset, includeVideo: false });
    const items = j.playlist || [];
    for (const x of items) {
      const mapped = model.playlist(x, user.id);
      if (mapped.fixed && mapped.id && sessionKey(currentId()) === key) {
        likedPlaylistCache = { key, id: mapped.id };
      }
      result.push(mapped);
    }
    if (!j.more || !items.length) return result;
  }
  fail("unsupported", "账号歌单数量超过插件当前支持范围");
}

export async function addToPlaylist({ id: value, trackIds = [] }) {
  requireAccount();
  const playlistId = id(value);
  const tracks = [...new Set(trackIds.map(id))];
  if (!tracks.length) return;
  await api("/api/playlist/manipulate/tracks", {
    op: "add",
    pid: playlistId,
    trackIds: JSON.stringify(tracks),
    imme: "true",
  });
}

// 「我喜欢的音乐」歌单封面；只在第一次需要时取一次。
async function likedCover(listId) {
  const cached = host.storage.get("likedCover");
  if (typeof cached === "string") return cached;
  const j = await api("/api/v6/playlist/detail", { id: listId, n: 0, s: 0 });
  const cover = String(j.playlist?.coverImgUrl || "");
  host.storage.set("likedCover", cover);
  return cover;
}

// 收藏时间由「我喜欢的音乐」歌单的 trackIds[].at 提供；like/get 只返回 id，顺序不是收藏时间。
async function likedOrder(user) {
  const listId = await likedPlaylistId(user);
  if (!listId) return null;
  let j;
  try {
    // n=0 只要 trackIds，不把整张歌单的歌曲详情一起拉下来。
    j = await api("/api/v6/playlist/detail", { id: listId, n: 0, s: 0 });
  } catch (e) {
    // 缓存的歌单编号失效时清掉，下次重新查找；登录问题仍然原样上报。
    if (e.code === "signIn") throw e;
    host.storage.remove("likedListId");
    return null;
  }
  const items = (j.playlist?.trackIds || []).map((x) => [String(x.id), Number(x.at) || 0]);
  if (!items.length) return null;
  // 最新收藏在前；没有时间戳的条目排在最后，并保持接口原有顺序。
  items.sort((a, b) => b[1] - a[1]);
  return items.map(([value]) => value);
}

async function likedIds() {
  const user = requireAccount();
  const cached = host.storage.get("likedIds");
  if (Array.isArray(cached) && Date.now() - (host.storage.get("likedAt") || 0) < LIKED_TTL) return cached;
  const j = await api("/api/song/like/get", { uid: user.id });
  const ids = (j.ids || []).map(String);
  host.storage.set("likedIds", ids);
  host.storage.set("likedAt", Date.now());
  return ids;
}

async function likedPlaylistId(user) {
  const key = sessionKey(user.id);
  if (likedPlaylistCache?.key === key) return likedPlaylistCache.id;
  const stored = host.storage.get("likedListId");
  if (stored) {
    if (sessionKey(currentId()) === key) likedPlaylistCache = { key, id: String(stored) };
    return String(stored);
  }
  for (let offset = 0; offset < 10000; offset += 1000) {
    const j = await api("/api/user/playlist", { uid: user.id, limit: 1000, offset, includeVideo: false });
    const items = j.playlist || [];
    const found = items.find((x) => isLikedPlaylist(x, user.id));
    if (found?.id != null) {
      const value = String(found.id);
      if (sessionKey(currentId()) === key) {
        likedPlaylistCache = { key, id: value };
        host.storage.set("likedListId", value);
        // 列表里顺手就有封面，省一次详情请求。
        if (found.coverImgUrl && !host.storage.get("likedCover")) host.storage.set("likedCover", String(found.coverImgUrl));
      }
      return value;
    }
    if (!j.more || !items.length) return "";
  }
  return "";
}

async function likedSnapshot(refresh) {
  const user = requireAccount();
  const key = sessionKey(user.id);
  const ttl = refresh ? LIKED_TTL : LIKED_PAGE_TTL;
  if (likedCache?.key === key && Date.now() - likedCache.fetchedAt < ttl) return likedCache;
  let entries = null;
  let known = new Map();
  const playlistId = await likedPlaylistId(user);
  if (playlistId) {
    // n=0 只要 trackIds 和收藏时间，详情按页再补；接口不保证顺序，按收藏时间倒序排。
    const j = await api("/api/v6/playlist/detail", { id: id(playlistId), n: 0, s: 0 });
    const p = j.playlist;
    if (p && Array.isArray(p.trackIds) && p.trackIds.length) {
      entries = p.trackIds
        .map((x) => ({ id: String(x.id), at: Number(x.at) || 0, added: model.timestamp(x.at) }))
        .sort((a, b) => b.at - a.at)
        .map(({ id: trackId, added }) => ({ id: trackId, added }));
      const privileges = new Map((j.privileges || []).map((x) => [String(x.id), x]));
      known = new Map((p.tracks || []).map((x) => [String(x.id), model.track(x, privileges.get(String(x.id)))]));
    } else if (p && !Number(p.trackCount) && Array.isArray(p.trackIds)) {
      entries = [];
    }
  }
  // 找不到红心歌单或详情缺少曲目编号时，回退到喜欢编号列表接口。
  if (!entries) {
    entries = (await likedIds()).map((trackId) => ({ id: trackId, added: "" }));
    known = new Map();
  }
  const snapshot = { key, fetchedAt: Date.now(), entries, known };
  if (sessionKey(currentId()) === key) {
    likedCache = snapshot;
    // likedIds 的短缓存跟着排序结果走，isLiked 这类查询不用重新打接口。
    host.storage.set("likedIds", entries.map((x) => x.id));
    host.storage.set("likedAt", Date.now());
  }
  return snapshot;
}

export async function liked({ offset = 0 }) {
  const start = offsetOf(offset);
  const snapshot = await likedSnapshot(start === 0);
  const slice = snapshot.entries.slice(start, start + PAGE);
  const missing = [...new Set(slice.map((x) => x.id).filter((x) => !snapshot.known.has(x)))];
  for (const track of await details(missing)) snapshot.known.set(track.id, track);
  return {
    tracks: slice.map(({ id: trackId, added }) => attachAdded(snapshot.known.get(trackId), added)),
    more: start + PAGE < snapshot.entries.length,
  };
}

export async function isLiked({ ids = [] }) {
  if (!hasSession()) return Object.fromEntries(ids.map((x) => [x, false]));
  const set = new Set(await likedIds());
  return Object.fromEntries(ids.map((x) => [x, set.has(String(x))]));
}

export async function like({ id: value, on }) {
  requireAccount();
  await api("/api/radio/like", { alg: "itembased", trackId: id(value), like: Boolean(on), time: "3" });
  likedCache = null;
  host.storage.remove("likedIds");
  host.storage.remove("likedAt");
}

// 心动模式：接着当前歌曲继续推荐。接口只认「我喜欢的音乐」歌单作为上下文，seed 是接着哪首放。
const HEARTBEAT = "heartbeat";
const ROAM = "roam";
const PERSONAL_RADAR = "3136952023"; // 私人雷达歌单：官方的个性化雷达入口

async function heartbeatSeed() {
  try {
    const [played] = await recent();
    if (played?.id) return String(played.id);
  } catch (e) {
    if (e.code === "signIn") throw e;
  }
  const [liked] = await likedIds();
  if (liked) return String(liked);
  fail("unavailable", "心动模式需要先收藏或播放一些歌曲");
}

export async function station({ id: value = "", seed = "" }) {
  // 私人漫游：客户端的私人 FM，不需要 seed，翻页即换一批。
  if (String(value).split(":")[0] === ROAM) {
    requireAccount();
    const j = await api("/api/v1/radio/get", {});
    const tracks = (j.data || []).filter((x) => x?.id).map((x) => model.track(x, x.privilege));
    if (!tracks.length) fail("unavailable", "私人漫游暂时没有可推荐的歌曲");
    return { tracks, more: true };
  }
  if (String(value).split(":")[0] !== HEARTBEAT) fail("unsupported", "不支持这个电台");
  const user = requireAccount();
  const explicit = Boolean(seed);
  const start = seed ? id(seed) : await heartbeatSeed();
  const playlistId = await likedPlaylistId(user);
  if (!playlistId) fail("unavailable", "心动模式需要先收藏或播放一些歌曲");
  const j = await api("/api/playmode/intelligence/list", {
    songId: start, type: "fromPlayOne", playlistId, startMusicId: start, count: 100,
  });
  const seen = new Set([start]);
  const tracks = [];
  // 把 seed 放在队首：宿主换队列时看到队首就是正在播放的歌，会接着播完它（不重新加载），
  // 播完后自然进入推荐。续批时 seed 是队列最后一首，宿主追加时会按 key 去重。
  if (explicit) {
    try {
      const [lead] = await details([start]);
      if (lead && !lead.unavailable) tracks.push(lead);
    } catch (e) {
      if (e.code === "signIn") throw e;
    }
  }
  // 接口返回 { id, recommended, songInfo } 的列表；songInfo 是 v3 歌曲数据，去重并跳过 seed 本身。
  for (const item of j.data || []) {
    const song = item?.songInfo;
    if (!song?.id || seen.has(String(song.id))) continue;
    seen.add(String(song.id));
    tracks.push(model.track(song, song.privilege));
  }
  if (!tracks.length) fail("unavailable", "心动模式暂时没有可推荐的歌曲");
  return { tracks, more: true };
}

export async function savedAlbums({ offset = 0 }) {
  requireAccount();
  const j = await api("/api/album/sublist", { limit: PAGE, offset: offsetOf(offset), total: true });
  // 音乐库的原始数据读取路径要求数组；返回空数组时结束分页。
  return (j.data || []).map((x) => ({ ...model.album(x), saved: true }));
}

export async function saveAlbum({ id: value, on }) {
  requireAccount();
  await api(`/api/album/${on ? "sub" : "unsub"}`, { id: id(value) });
}

export async function recent() {
  requireAccount();
  const j = await api("/api/play-record/song/list", { limit: 50 });
  return (j.data?.list || []).filter((x) => x.data?.id).map((x) => model.track(x.data));
}

// 首页结构照网易云客户端：/api/homepage/block/page 的推荐流打底，
// 再补客户端首页有而 feed 里没有的（每日推荐、私人雷达、榜单精选）。
async function feedBlocks() {
  const j = await api("/api/homepage/block/page", { refresh: false, cursor: "" });
  return j.data?.blocks || [];
}

const feedResources = (b) => (b.creatives || []).flatMap((c) => c.resources || []);
const feedTitle = (b) => ((b.uiElement?.subTitle?.title) || "").trim();

function feedPlaylist(r, split = false) {
  const ui = r.uiElement || {};
  const ext = r.resourceExtInfo || {};
  const raw = (ui.mainTitle?.title) || "";
  const s = String(raw).trim();
  const i = s.indexOf("|");
  const [name, subtitle] = split && i > 0 ? [s.slice(0, i).trim(), s.slice(i + 1).trim()] : [s, ""];
  return {
    id: String(r.resourceId), name, subtitle,
    imageUrl: String(ui.image?.imageUrl || "").replace(/^http:\/\//, "https://"),
    plays: ext.playCount || 0,
  };
}

function feedSong(r) {
  const ext = r.resourceExtInfo || {};
  const song = ext.songData || ext.song;
  if (!song) return null;
  const track = model.track(song, ext.songPrivilege);
  if (!track.album.imageUrl) {
    track.album = { ...track.album, imageUrl: String(r.uiElement?.image?.imageUrl || "").replace(/^http:\/\//, "https://") };
  }
  return track;
}

// 客户端首页的「按你口味推荐」雷达歌单用feed里给的名字；官方账号下其余的雷达补齐。
const OFFICIAL_RADAR_OWNER = "1463586082";
let radarCache = null;
function officialRadars() {
  if (!radarCache) {
    radarCache = api("/api/user/playlist", { uid: OFFICIAL_RADAR_OWNER, limit: 1000, offset: 0 })
      .then((r) => (r.playlist || []).filter((p) => /雷达/.test(p.name)))
      .catch((e) => {
        radarCache = null;
        throw e;
      });
  }
  return radarCache;
}

export async function home() {
  const j = await api("/api/personalized/playlist", { limit: 24, total: true, n: 1000 });
  const sections = [];
  let featured = 0;
  if (hasSession()) {
    // 宿主把前两个 Mode 画成大卡、第三个起画成小行。小行一行放 3 个，所以这里排成
    // 「心动模式 / 我喜欢的音乐 / 最近播放」正好填满一行；前两张大卡用每日推荐和推荐歌单填。
    const extra = [];
    const account = host.storage.get("account");
    if (account?.id) {
      try {
        const listId = await likedPlaylistId(account);
        if (listId) {
          let cover = "";
          try { cover = await likedCover(listId); } catch (_) { /* 封面拿不到就留空 */ }
          extra.push({ title: t("我喜欢的音乐"), subtitle: t("从你收藏的歌曲继续"), playlist: listId, imageUrl: cover });
        }
      } catch (_) { /* 取不到就不放这一行 */ }
    }
    try {
      const tracks = (await recent()).slice(0, 50);
      if (tracks.length) extra.push({ title: t("最近播放"), subtitle: t("接着上次的收听"), tracks });
    } catch (_) { /* 最近播放取不到就不放这一行 */ }
    // 私人漫游：客户端首页的常驻入口。
    extra.push({ title: t("私人漫游"), subtitle: t("根据你的口味无限推荐"), station: ROAM });

    const heroes = [];
    let daily = false;
    try {
      const d = await api("/api/v3/discovery/recommend/songs", {});
      const tracks = (d.data?.dailySongs || []).map((x) => model.track(x));
      if (tracks.length) {
        heroes.push({ title: t("每日推荐"), subtitle: t("根据你的听歌喜好更新"), tracks });
        daily = true;
      }
    } catch (e) {
      if (e.code === "signIn") throw e;
    }
    // 私人雷达：和客户端一样用大卡，今天的第一首做副标题。
    try {
      const radar = await api("/api/v6/playlist/detail", { id: PERSONAL_RADAR, n: 1000, s: 0 });
      const p = radar.playlist;
      if (p) {
        const first = (p.tracks || [])[0];
        heroes.push({
          title: t("私人雷达"),
          subtitle: first ? t("今天从「{name}」听起", { name: first.name || "" }) : t("每天更新 35 首"),
          playlist: PERSONAL_RADAR,
          imageUrl: String(p.coverImgUrl || "").replace(/^http:\/\//, "https://"),
        });
      }
    } catch (_) { /* 雷达取不到就用推荐歌单补位 */ }
    const playlists = (j.result || []).map((x) => model.playlist(x, currentId()));
    while (heroes.length < 2 && featured < playlists.length) {
      const p = playlists[featured++];
      heroes.push({ title: p.name, subtitle: p.owner, playlist: p.id, imageUrl: p.imageUrl });
    }
    while (heroes.length < 2 && extra.length) heroes.push(extra.shift());
    sections.push({ style: "modes", modes: [...heroes, { title: t("心动模式"), subtitle: t("接着当前歌曲继续推荐"), station: HEARTBEAT }, ...extra] });
    if (!daily) sections.push({ title: t("每日推荐"), links: [{ title: t("每日推荐歌曲"), page: "daily", subtitle: t("根据你的听歌喜好更新") }] });

    // 推荐流：推荐歌单、为你推荐的歌曲、雷达歌单，顺序照客户端首页。
    let feed = [];
    try {
      feed = await feedBlocks();
    } catch (_) { /* feed 失败时退回个性化歌单 */ }
    const by = new Map(feed.map((b) => [b.blockCode, b]));
    const rcmd = by.get("HOMEPAGE_BLOCK_PLAYLIST_RCMD");
    const seen = new Set();
    const lists = [
      ...(rcmd ? feedResources(rcmd).map((r) => feedPlaylist(r)) : []),
      ...playlists.slice(featured),
    ].filter((p) => p.id && !seen.has(String(p.id)) && seen.add(String(p.id)));
    if (lists.length) sections.push({ title: t("推荐歌单"), style: "shelf", playlists: lists.slice(0, 24) });

    const style = by.get("HOMEPAGE_BLOCK_STYLE_RCMD");
    if (style) {
      const raw = feedResources(style).map(feedSong).filter(Boolean);
      try {
        const hydrated = await details([...new Set(raw.map((x) => x.id))]);
        const full = new Map(hydrated.filter((x) => x.name && x.name !== t("歌曲暂不可用")).map((x) => [x.id, x]));
        const tracks = raw.map((x) => full.get(x.id) || x);
        if (tracks.length) sections.push({ title: feedTitle(style) || t("为你推荐"), style: "songs", tracks: tracks.slice(0, 24) });
      } catch (_) {
        if (raw.length) sections.push({ title: feedTitle(style) || t("为你推荐"), style: "songs", tracks: raw.slice(0, 24) });
      }
    }

    const mgc = by.get("HOMEPAGE_BLOCK_MGC_PLAYLIST");
    let radars = [];
    try {
      radars = await officialRadars();
    } catch (_) { /* 官方雷达取不到就只放 feed 里的 */ }
    const radarSeen = new Set();
    const radarLists = [
      ...(mgc ? feedResources(mgc).map((r) => feedPlaylist(r, true)) : []),
      ...radars.map((p) => {
        const s = String(p.name || "").trim();
        const i = s.indexOf("|");
        return {
          id: String(p.id),
          name: i > 0 ? s.slice(0, i).trim() : s,
          subtitle: i > 0 ? s.slice(i + 1).trim() : "",
          imageUrl: String(p.coverImgUrl || "").replace(/^http:\/\//, "https://"),
          plays: p.playCount || 0,
        };
      }),
    ].filter((p) => p.id && !radarSeen.has(String(p.id)) && radarSeen.add(String(p.id)));
    if (radarLists.length) sections.push({ title: (mgc && feedTitle(mgc)) || t("雷达歌单"), style: "shelf", playlists: radarLists });
  } else {
    sections.push({ title: t("推荐歌单"), style: "shelf", playlists: (j.result || []).map((x) => model.playlist(x, currentId())) });
  }
  // 榜单精选：客户端首页的歌单榜前几名，前三名可见。
  try {
    const tops = await api("/api/toplist/detail");
    const charts = (tops.list || [])
      .filter((x) => x.tracks && x.tracks.length)
      .slice(0, 4)
      .map((x) => ({
        ...model.playlist(x, currentId()),
        description: x.updateFrequency || "",
        tracks: x.tracks.slice(0, 3).map((song, i) => ({
          id: `${x.id}-${i}`,
          name: song.first || "",
          artists: [{ id: "", name: song.second || "" }],
        })),
      }));
    if (charts.length) sections.push({ title: t("榜单精选"), style: "charts", playlists: charts });
  } catch (_) { /* 榜单取不到就省略 */ }
  sections.push({ title: t("发现音乐"), links: [{ title: t("排行榜"), page: "chart" }, { title: t("最新专辑"), page: "new-albums" }, { title: t("歌单广场"), page: "square" }] });
  return { title: t("网易云音乐"), sections };
}

// ── 发现 ──
// 照搬网易云客户端「发现」的结构：精选、歌单广场、排行榜和一排风格频道。
// page 形如「tab:参数」；云盘页保留「cloud[:偏移]」的旧格式，宿主导航直接指向它。

const FEATURED_OFFICIAL = "1463586082"; // 「云音乐官方歌单」账号：官方歌单和雷达歌单都在这里
let officialCache = null;
let catalogueCache = null;

function splitTitle(raw) {
  // 雷达歌单的名字是「华语私人雷达 | 最懂你的华语推荐 每日更新35首」，标题和说明分开显示
  const s = String(raw || "").trim();
  const i = s.indexOf("|");
  return i > 0 ? [s.slice(0, i).trim(), s.slice(i + 1).trim()] : [s, ""];
}

function cover(u, size = 512) {
  const url = String(u || "").replace(/^http:\/\//, "https://").split("?")[0];
  return /\.music\.126\.net\//.test(url) ? `${url}?param=${size}y${size}` : url;
}

function featuredPlaylist(x) {
  const [name, subtitle] = splitTitle(x.name);
  return {
    id: String(x.id), name, imageUrl: cover(x.coverImgUrl || x.picUrl),
    subtitle, plays: x.playCount || 0,
    description: x.description || "", owner: x.creator?.nickname || "",
    trackCount: x.trackCount || 0,
  };
}

function officialLists() {
  if (!officialCache) {
    officialCache = api("/api/user/playlist", { uid: FEATURED_OFFICIAL, limit: 1000, offset: 0 })
      .then((r) => r.playlist || [])
      .catch((e) => {
        officialCache = null;
        throw e;
      });
  }
  return officialCache;
}

// 客户端「精选」里的官方歌单是按人挑的，接口没公开。官方账号下播放量高的几张
// 基本就是每周更新的那些（一周新歌、流行趋势…）。
async function officialPicks() {
  return (await officialLists())
    .filter((p) => !/雷达/.test(p.name) && p.playCount >= 1e6)
    .sort((a, b) => b.updateTime - a.updateTime)
    .slice(0, 18)
    .map(featuredPlaylist);
}

async function newSongs() {
  const j = await api("/api/personalized/newsong", { limit: 24 });
  const songs = (j.result || []).map((x) => x.song).filter(Boolean);
  return hydrate(songs);
}

// 歌曲列表补详情（专辑封面、可播性），拿不到详情就退回原始数据。
async function hydrate(songs) {
  if (!songs || !songs.length) return [];
  let full = [];
  try {
    full = await details(songs.map((s) => String(s.id)).filter((x) => /^\d+$/.test(x)));
  } catch (_) { /* 详情失败就用原始数据 */ }
  // details 对缺失的 id 补的是占位曲，不能拿它覆盖原始数据。
  const by = new Map(full.filter((x) => x.name && x.name !== t("歌曲暂不可用")).map((x) => [x.id, x]));
  return songs.map((s) => by.get(String(s.id)) || model.track(s, s.privilege));
}

async function settledJobs(jobs) {
  const parts = await Promise.allSettled(jobs);
  const out = parts.map((p) => (p.status === "fulfilled" ? p.value : null));
  if (out.every((x) => !x || !x.length)) {
    const failed = parts.find((p) => p.status === "rejected");
    if (failed) throw failed.reason;
  }
  return out;
}

// 首页风格的榜单卡：带前三名。/api/toplist/detail 返回各榜前三名曲目。
async function chartCards(limit = 0) {
  const j = await api("/api/toplist/detail");
  const list = (j.list || []).filter((x) => x.tracks && x.tracks.length);
  return (limit ? list.slice(0, limit) : list).map((x) => ({
    ...model.playlist(x, currentId()),
    description: x.updateFrequency || "",
    tracks: x.tracks.slice(0, 3).map((song, i) => ({
      id: `${x.id}-${i}`,
      name: song.first || "",
      artists: [{ id: "", name: song.second || "" }],
    })),
  }));
}

// 精选 tab：官方歌单、最新音乐、榜单精选，和客户端「精选」一致。
async function featureTab() {
  const [lists, songs, tops] = await settledJobs([officialPicks(), newSongs(), chartCards(4)]);
  const sections = [];
  if (lists && lists.length) sections.push({ title: t("官方歌单"), style: "shelf", playlists: lists });
  if (songs && songs.length) sections.push({ title: t("最新音乐"), style: "songs", tracks: songs });
  if (tops && tops.length) sections.push({ title: t("排行榜"), style: "charts", playlists: tops });
  return { title: t("精选"), sections };
}

// 歌单广场：一排常用分类，后面「更多分类」按语种/风格/场景/情感/主题分组。
const SQUARE = ["推荐", "官方", "精品", "华语", "流行", "摇滚", "民谣", "电子", "轻音乐"];

function catalogue() {
  if (!catalogueCache) {
    catalogueCache = api("/api/playlist/catalogue").catch((e) => {
      catalogueCache = null;
      throw e;
    });
  }
  return catalogueCache;
}

async function squareTab(cat) {
  const chip = (c) => ({ title: t(c), page: `square:${c}`, selected: c === cat });
  const [lists, cats] = await Promise.all([
    cat === "推荐"
      ? api("/api/personalized/playlist", { limit: 60, total: true }).then((r) => r.result || [])
      : cat === "官方"
        ? officialLists().then((xs) => xs.filter((p) => !/雷达/.test(p.name)).sort((a, b) => b.playCount - a.playCount).slice(0, 60))
        : cat === "精品"
          ? api("/api/playlist/highquality/list", { cat: "全部", limit: 60 }).then((r) => r.playlists || [])
          : api("/api/playlist/list", { cat, order: "hot", limit: 60, offset: 0, total: true }).then((r) => r.playlists || []),
    catalogue().catch(() => null),
  ]);
  const row = SQUARE.map(chip);
  if (!SQUARE.includes(cat)) row.push(chip(cat));
  if (cats && cats.sub) {
    const groups = Object.entries(cats.categories || {}).map(([k, title]) => ({
      title: t(title),
      options: cats.sub.filter((x) => String(x.category) === k).map((x) => chip(x.name)),
    }));
    row.push({ title: t("更多分类"), page: "", groups });
  }
  return {
    title: t("歌单广场"),
    filters: [row],
    sections: [{ title: "", style: "grid", playlists: lists.map((x) => model.playlist(x, currentId())) }],
  };
}

// 排行榜 tab：官方榜带前三名，其余按分组只给封面。
async function chartTab() {
  const j = await api("/api/toplist/detail/v2");
  const sections = [];
  for (const g of j.data || []) {
    const list = (g.list || []).filter((x) => x.id && x.targetType === "PLAYLIST");
    if (!list.length) continue;
    if (g.displayType === "TOP_3") {
      sections.push({
        title: g.name,
        style: "charts",
        playlists: list.map((x) => ({
          id: String(x.id), name: x.name, imageUrl: cover(x.coverUrl),
          description: x.updateFrequency || "",
          tracks: (x.tracks || []).slice(0, 3).map((song, i) => ({ id: `${x.id}-${i}`, name: song.first || "", artists: [{ id: "", name: song.second || "" }] })),
        })),
      });
    } else {
      sections.push({
        title: g.name,
        style: "grid",
        playlists: list.map((x) => ({ id: String(x.id), name: x.name, imageUrl: cover(x.coverUrl || x.firstCoverUrl), subtitle: x.updateFrequency || "" })),
      });
    }
  }
  return { title: t("排行榜"), sections };
}

// 风格频道在客户端里是单独搭的页面，接口没公开，这里用同名的歌单分类代替。
const STYLES = [
  ["欧美", "欧美"], ["情歌", "浪漫"], ["出行", "旅行"], ["R&B", "R&B/Soul"], ["放松", "放松"],
  ["驾车", "驾车"], ["摇滚", "摇滚"], ["跑步", "运动"], ["说唱", "说唱"], ["电音", "电子"],
  ["OST", "影视原声"], ["舞蹈", "舞曲"], ["乡村乐", "乡村"], ["经典", "经典"], ["粤语", "粤语"],
  ["K-Pop", "韩语"], ["日语", "日语"], ["游戏", "游戏"], ["轻音乐", "轻音乐"], ["二次元", "ACG"],
  ["古典", "古典"], ["儿歌", "儿童"], ["爵士", "爵士"], ["民谣", "民谣"], ["拉丁", "拉丁"],
  ["国风", "古风"], ["蓝调", "蓝调"], ["乐器", "器乐"], ["华语", "华语"], ["专注", "学习"],
];

// 顶部分类卡：精选、歌单广场、排行榜、我的云盘，后面是风格频道。
const TABS = [
  ["精选", "feature"], ["歌单广场", "square"], ["排行榜", "chart"], ["我的云盘", "cloud"],
  ...STYLES.map(([title]) => [title, `style:${title}`]),
];

function discoverTabs(active) {
  return TABS.map(([title, page]) => ({ title: t(title), page, selected: page === active }));
}

async function styleTab(name) {
  const cat = (STYLES.find(([title]) => title === name) || [name, name])[1];
  const [best, hot] = await settledJobs([
    api("/api/playlist/highquality/list", { cat, limit: 18 }).then((r) => (r.playlists || []).map((x) => model.playlist(x, currentId()))),
    api("/api/playlist/list", { cat, order: "hot", limit: 48, offset: 0, total: true }).then((r) => (r.playlists || []).map((x) => model.playlist(x, currentId()))),
  ]);
  const sections = [];
  if (best && best.length) sections.push({ title: t("精品歌单"), style: "shelf", playlists: best });
  if (hot && hot.length) sections.push({ title: t("热门歌单"), style: "grid", playlists: hot });
  return { title: t(name), sections };
}

async function cloudPage(page) {
  requireAccount();
  const rawOffset = page === "cloud" ? "0" : page.slice(6);
  if (!/^\d+$/.test(rawOffset) || !Number.isSafeInteger(Number(rawOffset))) fail("unsupported", "不支持这个发现页面");
  const offset = Number(rawOffset);
  const j = await api("/api/v1/cloud/get", { limit: PAGE, offset });
  if (!Array.isArray(j.data)) fail("failed", "网易云返回了无法识别的响应，请稍后重试");
  const next = offset + j.data.length;
  const more = j.data.length > 0 && (j.hasMore == null ? Number(j.count) > next : j.hasMore === true || j.hasMore === 1);
  const sections = [{ title: t("我的云盘"), tracks: j.data.map((x) => model.cloudTrack(x)), empty: t("云盘中还没有歌曲") }];
  const links = [];
  if (offset > 0) links.push({ title: t("上一页"), page: `cloud:${Math.max(0, offset - PAGE)}` });
  if (more) links.push({ title: t("下一页"), page: `cloud:${next}` });
  if (links.length) sections.push({ links });
  return {
    title: t("我的云盘"), sections,
    tabs: discoverTabs("cloud"),
    // 新版宿主的发现页通过 filters 翻页，保留 links 兼容旧版页面。
    filters: links.length ? [links] : [],
  };
}

export async function browse({ page = "" }) {
  // 云盘（含分页）和每日推荐保留独立页面；其余按客户端发现的 tab 结构走。
  if (page === "cloud" || page.startsWith("cloud:")) return cloudPage(page);
  if (page === "daily") {
    requireAccount();
    const j = await api("/api/v3/discovery/recommend/songs", {});
    return { title: t("每日推荐歌曲"), sections: [{ tracks: (j.data?.dailySongs || []).map((x) => model.track(x)) }] };
  }
  if (page === "new-albums") {
    const j = await api("/api/discovery/newAlbum");
    return { title: t("最新专辑"), sections: [{ style: "grid", albums: (j.albums || []).map(model.album) }] };
  }
  // 旧的分类分页链接（playlists:分类:偏移）重定向进歌单广场，保持首页入口可用。
  if (page.startsWith("playlists:")) {
    const [, category = "全部"] = page.split(":");
    const body = await squareTab(category);
    return { tabs: discoverTabs("square"), ...body };
  }
  const [tab, ...rest] = String(page || "feature").split(":");
  const arg = rest.join(":");
  if (!["feature", "square", "chart", "style"].includes(tab)) fail("unsupported", "不支持这个发现页面");
  const active = tab === "style" ? `style:${arg || STYLES[0][0]}` : tab;
  const body = await (tab === "square" ? squareTab(arg || "推荐")
    : tab === "chart" ? chartTab()
    : tab === "style" ? styleTab(arg || STYLES[0][0])
    : featureTab());
  return { tabs: discoverTabs(active), ...body };
}

export async function stream({ id: value, quality = "high" }) {
  const levels = { hires: "hires", lossless: "lossless", high: "exhigh", standard: "standard" };
  const order = Object.keys(levels);
  const setting = typeof host.setting === "function" ? host.setting("quality") : "";
  // 插件设置优先于宿主的默认档位；空设置保留原来的跟随行为。
  const selected = order.includes(setting) ? setting : order.includes(quality) ? quality : "high";
  const songId = id(value);
  for (const candidate of order.slice(order.indexOf(selected))) {
    const level = levels[candidate];
    const j = await api("/api/song/enhance/player/url/v1", { ids: JSON.stringify([songId]), level, encodeType: "flac" });
    const s = j.data?.[0];
    // 无完整音频时只向下尝试；登录失效、网络和验证错误由 api 原样报告。
    if (!s?.url || (s.freeTrialInfo && s.freeTrialInfo !== "null")) continue;
    if (!/^https?:\/\//i.test(s.url)) fail("unavailable", "网易云未返回有效的音频地址");
    return { url: s.url.replace(/^http:\/\//i, "https://"), type: s.type || "mp3", quality: s.level || level, bitRate: s.br || 0, size: s.size || 0 };
  }
  fail("unavailable", hasSession() ? "此歌曲需要会员、单独购买，或当前地区无版权；不会以试听片段代替完整歌曲" : "此歌曲需要登录或相应会员权限，请先扫码登录网易云音乐");
}

const lyricText = (value) => typeof value === "string" ? value : value?.lyric || "";
// 网易云会用「暂无歌词」「纯音乐」等占位行代替空歌词，不能只判断字符串是否为空。
const LYRIC_PLACEHOLDER = /^(暂无歌词|无歌词|纯音乐|纯音乐，?请欣赏)$/;
function missingOnlineLyrics(lrc, response) {
  if (response?.nolyric || response?.uncollected) return true;
  const text = lrc.replace(/\[[^\]]*\]/g, "").trim();
  return !text || LYRIC_PLACEHOLDER.test(text);
}

export async function lyrics({ id: value }) {
  const songId = id(value);
  const j = await api("/api/song/lyric", { id: songId, tv: -1, lv: -1, rv: -1, kv: -1, _nmclfl: 1 });
  let lrc = j.lrc?.lyric || "";
  let translation = j.tlyric?.lyric || "";
  // 云盘歌曲没有在线歌词时，取上传文件内嵌的 LYRICS 标签；普通曲库文件不带歌词。
  const account = hasSession() ? host.storage.get("account") : null;
  if (missingOnlineLyrics(lrc, j) && account?.id) {
    try {
      const cloud = await api("/api/cloud/lyric/get", { userId: account.id, songId, lv: -1, kv: -1 });
      const embedded = lyricText(cloud.lrc);
      if (embedded.trim()) {
        lrc = embedded;
        translation = lyricText(cloud.tlyric);
      }
    } catch (_) { /* 内嵌歌词是可选的，取不到时保持无歌词 */ }
  }
  const hideTranslation = typeof host.setting === "function" && host.setting("hideLyricTranslation") === "true";
  return { lrc, translation: hideTranslation ? "" : translation };
}

// 歌曲评论：热门评论取接口返回的 hotComments 精选列表，最新评论按 offset 分页。
export async function comments({ id: value, sort = "new", offset = 0 }) {
  const songId = id(value);
  const start = offsetOf(offset);
  const hot = sort === "hot";
  const j = await api(`/api/v1/resource/comments/R_SO_4_${songId}`, { rid: songId, limit: COMMENT_PAGE, offset: start });
  const list = hot ? j.hotComments : j.comments;
  return {
    comments: (Array.isArray(list) ? list : []).map(model.comment),
    total: Number(j.total) || 0,
    more: hot ? false : Boolean(j.more),
  };
}

export function trackMenu() {
  return [
    { id: "heartbeat", title: t("从这里开始心动模式") },
    { id: "open-netease", title: t("在网易云音乐网页打开") },
  ];
}

export function menuAction({ id: action, track }) {
  if (action === "heartbeat") return { station: { id: HEARTBEAT, seed: id(track?.id) } };
  if (action !== "open-netease") fail("unsupported", "未知菜单操作");
  host.openURL(`https://music.163.com/song?id=${id(track.id)}`);
  return {};
}
