-- CELSE Geliştirmeleri — SandFly Lua Script (Script API v8)
-- Author: Ferhat
-- Package: com.adalet

local manifest = {
  id = 'ferhat.celse-gelistirmeleri',
  name = 'CELSE Geliştirmeleri',
  author = 'Ferhat',
  version = '1.0.6',
  minApiVersion = 6,
  testedApiVersion = 8,
  homepage = 'https://github.com/ferhatbkr/sandfly-scripts',
  description = 'CELSE (UYAP Avukat Mobil) uygulaması için erişilebilirlik geliştirmeleri: anasayfa bildirim ve ajanda iyileştirmeleri, bildirim okundu/okunmadı eylemleri, ajanda takvim gün adları ve duruşma birleştirme, dosya sorgula anahtar birleştirme, dosya detay evrak/taraf eylemleri, duruşma takip özet okuma ve duruşmalarım hızlı eylemleri. Tüm özellikler ayarlardan açılıp kapatılabilir.',
  apps = { 'com.adalet' },
  permissions = { 'screen', 'speech', 'actions', 'input' },
  settings = {
    {
      key = 'homeNotificationPager',
      type = 'switch',
      title = 'Anasayfa: Önceki/Sonraki bildirim eylemleri',
      default = true,
    },
    {
      key = 'homeAgendaBadges',
      type = 'switch',
      title = 'Anasayfa: Ajanda günlerinde Bugün ve etkinlik bilgisi',
      default = true,
    },
    {
      key = 'homeExpandDayNames',
      type = 'switch',
      title = 'Anasayfa: Gün kısaltmalarını tam adla oku',
      default = true,
    },
    {
      key = 'homeSeeAllLabels',
      type = 'switch',
      title = 'Anasayfa: Tümünü Gör düğmelerini ayırt et',
      default = true,
    },
    {
      key = 'sectionHeadings',
      type = 'switch',
      title = 'Bölüm başlıklarını başlık olarak işaretle',
      default = true,
    },
    {
      key = 'notificationsActions',
      type = 'switch',
      title = 'Bildirimler: Okundu/Okunmadı eylemleri',
      default = true,
    },
    {
      key = 'notificationsCleanText',
      type = 'switch',
      title = 'Bildirimler: Bildirim ve Detay ifadelerini gizle',
      default = true,
    },
    {
      key = 'agendaMergeHearing',
      type = 'switch',
      title = 'Ajanda: Duruşma satırlarını birleştir (Takvim Durumu eylemi)',
      default = true,
    },
    {
      key = 'agendaCalendarDays',
      type = 'switch',
      title = 'Ajanda: Takvim günlerine gün adı, Bugün ve ay eylemleri ekle',
      default = true,
    },
    {
      key = 'agendaSkipDisabledDays',
      type = 'switch',
      title = 'Ajanda: Önceki ve sonraki ayın pasif günlerini atla',
      default = true,
    },
    {
      key = 'searchMergeSwitches',
      type = 'switch',
      title = 'Dosya Sorgula: Anahtarları açıklamalarıyla birleştir',
      default = true,
    },
    {
      key = 'searchHideSlash',
      type = 'switch',
      title = 'Dosya Sorgula: Yıl/Numara arasındaki / işaretini gizle',
      default = true,
    },
    {
      key = 'hideFileDetailButton',
      type = 'switch',
      title = 'Dosya kartlarında Dosya Detayı düğmesini birleştir',
      default = true,
    },
    {
      key = 'fileExpandCollapseState',
      type = 'switch',
      title = 'Dosya Detay: Genişletildi/Daraltıldı ve temiz taraf kartı',
      default = true,
    },
    {
      key = 'fileDocumentActions',
      type = 'switch',
      title = 'Dosya Detay: Evrak satırlarında Görüntüle ve Ekleri göster',
      default = true,
    },
    {
      key = 'hearingTrackCompact',
      type = 'switch',
      title = 'Duruşma Takip: Özet okuma ve hızlı eylemler',
      default = true,
    },
    {
      key = 'myHearingsActions',
      type = 'switch',
      title = 'Duruşmalarım: Kart eylemleri (sıfır riskli)',
      default = true,
    },
  },
}

-- ============================================================================
-- Sabitler ve Önbellekler
-- ============================================================================

local HOME_DAYS = {
  PZT = { name = 'Pazartesi', wday = 2 },
  SAL = { name = 'Salı', wday = 3 },
  ['ÇAR'] = { name = 'Çarşamba', wday = 4 },
  PER = { name = 'Perşembe', wday = 5 },
  CUM = { name = 'Cuma', wday = 6 },
  CMT = { name = 'Cumartesi', wday = 7 },
  PAZ = { name = 'Pazar', wday = 1 },
}

local WEEKDAYS = { 'Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar' }
local WDAY_TO_TR = { 'Pazar', 'Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi' }
local SHORT_WEEKDAYS = { 'Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Pzr' }

local TR_MONTHS = {
  Ocak = 1,
  ['Şubat'] = 2,
  Mart = 3,
  Nisan = 4,
  ['Mayıs'] = 5,
  Haziran = 6,
  Temmuz = 7,
  ['Ağustos'] = 8,
  ['Eylül'] = 9,
  Ekim = 10,
  ['Kasım'] = 11,
  ['Aralık'] = 12,
}

local SECTION_HEADINGS = {
  'Bildirimlerim',
  'Ajandam',
  'MAHKEME BİLGİLERİ',
  'DOSYA BİLGİLERİ',
  'DOSYA DURUMU VE TARAF BİLGİLERİ',
  'TARAF BİLGİLERİ',
}

local FORWARD_ACTION_IDS = {
  ['4096'] = true,
  ['16908347'] = true,
  ['16908361'] = true,
  scroll_forward = true,
  scroll_right = true,
  page_right = true,
}

local BACKWARD_ACTION_IDS = {
  ['8192'] = true,
  ['16908345'] = true,
  ['16908360'] = true,
  scroll_backward = true,
  scroll_left = true,
  page_left = true,
}

local loggedPagerActions = false
local loggedPagerScroll = false
local pagerScrollState = nil -- { from, to, count, scrollX }
local pagerHitStart = false
local pagerHitEnd = false
local contextTimerId = nil
local cachedTopBarTitle = nil
local cachedCalendarMonth = nil -- { title = 'Aralık 2026', month = 12, year = 2026 }

-- ============================================================================
-- Yardımcı Fonksiyonlar
-- ============================================================================

local function setting(key)
  return sf.settings.get(key)
end

local function trim(s)
  if type(s) ~= 'string' then
    return ''
  end
  return (s:gsub('^%s+', ''):gsub('%s+$', ''))
end

local function endsWith(s, suffix)
  if type(s) ~= 'string' or type(suffix) ~= 'string' then
    return false
  end
  if #suffix > #s then
    return false
  end
  return s:sub(-#suffix) == suffix
end

local function isTextView(node)
  return node ~= nil and endsWith(node.className, 'TextView')
end

local function sameBounds(a, b)
  if not a or not b then
    return false
  end
  return a.left == b.left and a.top == b.top and a.right == b.right and a.bottom == b.bottom
end

local function boundsArea(b)
  if not b then
    return 0
  end
  local w = b.right - b.left
  local h = b.bottom - b.top
  if w <= 0 or h <= 0 then
    return 0
  end
  return w * h
end

local function findIndexInChildren(children, item)
  if not children or not item then
    return nil
  end
  for i = 1, #children do
    local c = children[i]
    if sameBounds(c.bounds, item.bounds) and c.className == item.className then
      return i
    end
  end
  return nil
end

local function collectDirectTextViews(node)
  local out = {}
  if not node then
    return out
  end
  local children = node:children()
  if not children then
    return out
  end
  for i = 1, #children do
    local c = children[i]
    if isTextView(c) then
      local t = trim(c.text)
      if t ~= '' then
        out[#out + 1] = t
      end
    end
  end
  return out
end

local function findTopBar(listNode)
  if not listNode then
    return nil
  end
  local container = listNode:parent()
  if not container then
    return nil
  end
  local children = container:children()
  if not children then
    return nil
  end
  for i = 1, #children do
    local c = children[i]
    if not sameBounds(c.bounds, listNode.bounds) then
      if c:find({ contentDescription = 'Geri' }) ~= nil then
        return c
      end
    end
  end
  return nil
end

local function getTopBarTitle(listNode)
  local bar = findTopBar(listNode)
  if not bar then
    return nil
  end
  local tvs = bar:findAll({ className = 'TextView' }, 10)
  if not tvs then
    return nil
  end
  for i = 1, #tvs do
    local t = trim(tvs[i].text)
    if t ~= '' then
      return t
    end
  end
  return nil
end

local function clickTopBarButton(listNode, desc)
  local bar = findTopBar(listNode)
  if not bar then
    return false
  end
  local icon = bar:find({ contentDescription = desc })
  if not icon then
    return false
  end
  local node = icon
  for _ = 1, 3 do
    if node.clickable then
      node:click()
      return true
    end
    node = node:parent()
    if not node then
      break
    end
  end
  return false
end

local function hasBadgeNumber(item)
  if not item then
    return false
  end
  local children = item:children()
  if not children then
    return false
  end
  for i = 1, #children do
    local c = children[i]
    if not isTextView(c) and (c.childCount or 0) >= 1 then
      local inner = c:child(1)
      if isTextView(inner) then
        local t = trim(inner.text)
        if t:match('^%d+$') then
          return true
        end
      end
    end
  end
  return false
end

local function moveToggleWordToEnd(s)
  local trimmed = trim(s)
  local actionWord, rest = trimmed:match('^(Daralt)[,%s]+(.+)$')
  if not actionWord then
    actionWord, rest = trimmed:match('^(Genişlet)[,%s]+(.+)$')
  end
  if actionWord and rest and rest ~= '' then
    return rest .. ', ' .. actionWord, true
  end
  return trimmed, false
end

local function isExpandedAccordion(parent, item)
  if item then
    if item:find({ contentDescription = 'Daralt' }) ~= nil then
      return true
    end
    if item:find({ contentDescription = 'Genişlet' }) ~= nil then
      return false
    end
  end
  if not parent or parent.role ~= 'list' or not item then
    return false
  end
  local siblings = parent:children()
  local idx = findIndexInChildren(siblings, item)
  if not idx then
    return false
  end
  local nextSib = siblings[idx + 1]
  if nextSib == nil then
    return false
  end
  return (not nextSib.clickable) and ((nextSib.childCount or 0) > 0)
end

local function isNotificationListRow(item, parent)
  if not item or not item.clickable or not item.focusable then
    return false
  end
  if not parent or parent.role ~= 'list' then
    return false
  end
  return item:find({ contentDescription = 'Detay' }) ~= nil
    and item:find({ contentDescription = 'Bildirim' }) ~= nil
end

local function findMonthHeader(calendarContainer)
  if not calendarContainer then
    return nil, nil, nil
  end
  local children = calendarContainer:children()
  if not children then
    return nil, nil, nil
  end
  for i = 1, #children do
    local c = children[i]
    if isTextView(c) then
      local t = trim(c.text)
      local monthName, yearStr = t:match('^(%S+)%s+(%d%d%d%d)$')
      if monthName and yearStr and TR_MONTHS[monthName] then
        return t, TR_MONTHS[monthName], tonumber(yearStr)
      end
    end
  end
  return nil, nil, nil
end

local function findCalendarNavButton(calendarContainer, desc)
  if not calendarContainer then
    return nil
  end
  local icon = calendarContainer:find({ contentDescription = desc })
  if not icon then
    return nil
  end
  local node = icon
  for _ = 1, 3 do
    if node.clickable then
      return node
    end
    node = node:parent()
    if not node then
      break
    end
  end
  return nil
end

local function parseHearingCard(item)
  local tvs = collectDirectTextViews(item)
  if #tvs == 0 then
    return nil
  end
  local firstLine = tvs[1]
  local esas = trim(firstLine:match('^([^%-]+)') or firstLine)
  local saat = nil
  local tur = nil
  local sonuc = nil

  for i = 2, #tvs - 1 do
    local label = tvs[i]
    local val = tvs[i + 1]
    if endsWith(label, 'Tarihi') then
      saat = val:match('%d%d%.%d%d%.%d%d%d%d%s+(%d%d:%d%d)') or val:match('(%d%d:%d%d)')
    elseif label == 'İşlem' then
      tur = val
    elseif label == 'Sonuç' then
      sonuc = val
    end
  end

  local isMine = item:find({ text = 'Dosya Detayı' }) ~= nil
  return {
    esas = esas,
    saat = saat,
    tur = tur,
    sonuc = sonuc,
    isMine = isMine,
    tvs = tvs,
  }
end

local function collectDocumentRowText(item)
  local out = {}
  if not item then
    return out
  end
  local children = item:children()
  if not children then
    return out
  end
  for i = 1, #children do
    local c = children[i]
    if isTextView(c) then
      local t = trim(c.text)
      if t ~= '' then
        out[#out + 1] = t
      end
    elseif not c.clickable and (c.childCount or 0) == 1 then
      local inner = c:child(1)
      if isTextView(inner) then
        local t = trim(inner.text)
        if t:match('^%d+$') then
          out[#out + 1] = t
        end
      end
    end
  end
  return out
end

local function findViewButton(item)
  if not item then
    return nil
  end
  local icon = item:find({ contentDescription = 'Görüntüle' })
  if not icon then
    return nil
  end
  local node = icon
  for _ = 1, 3 do
    if node.clickable then
      return node
    end
    node = node:parent()
    if not node then
      break
    end
  end
  return nil
end

local function collectPagerDots(pager)
  local dots = {}
  if not pager then
    return dots
  end
  local pParent = pager:parent()
  if not pParent then
    return dots
  end
  local siblings = pParent:children()
  local pIdx = findIndexInChildren(siblings, pager)
  if not pIdx then
    return dots
  end
  for i = pIdx + 1, #siblings do
    local s = siblings[i]
    if (not s.clickable) and (not isTextView(s)) and ((s.childCount or 0) == 0) then
      dots[#dots + 1] = s
    end
  end
  return dots
end

local function findUniqueMaxIndex(values)
  if #values < 2 then
    return nil
  end
  local maxVal = values[1]
  local maxIdx = 1
  local tie = false
  for i = 2, #values do
    local v = values[i]
    if v > maxVal then
      maxVal = v
      maxIdx = i
      tie = false
    elseif v == maxVal then
      tie = true
    end
  end
  if tie then
    return nil
  end
  return maxIdx
end

local function detectPagerLimits(pager, card)
  -- Kaynak A: collection / collectionItem
  local col = pager and pager.collection
  local ci = card and card.collectionItem
  if col and ci then
    local total = (col.columns and col.columns > 1) and col.columns or col.rows
    local cur = (col.columns and col.columns > 1) and ci.column or ci.row
    if total and total > 1 and cur and cur >= 1 then
      return cur > 1, cur < total, 'collection'
    end
  end

  -- Kaynak B: Sayfa gösterge noktaları
  local dots = collectPagerDots(pager)
  if #dots >= 2 then
    local widths = {}
    local areas = {}
    for i = 1, #dots do
      local b = dots[i].bounds
      local w = b and (b.right - b.left) or 0
      widths[i] = w > 0 and w or 0
      areas[i] = boundsArea(b)
    end
    local activeIdx = findUniqueMaxIndex(widths) or findUniqueMaxIndex(areas)
    if activeIdx then
      return activeIdx > 1, activeIdx < #dots, 'dots'
    end
  end

  -- Kaynak C: sf.onScroll durumu
  if pagerScrollState and pagerScrollState.count and pagerScrollState.count > 0 then
    local fromIdx = pagerScrollState.from or 0
    local toIdx = pagerScrollState.to or fromIdx
    local cnt = pagerScrollState.count
    if fromIdx == 0 and toIdx == 0 and cnt == 1 then
      return false, false, 'scroll'
    end
    return fromIdx > 0, toIdx < (cnt - 1), 'scroll'
  end

  -- Fallback: son başarısız kaydırma sınırları
  return (not pagerHitStart), (not pagerHitEnd), 'fallback'
end

local function matchActionDirection(actions, idTable, labelPatterns)
  if not actions then
    return nil
  end
  for i = 1, #actions do
    local act = actions[i]
    local idKey = act.id ~= nil and tostring(act.id):lower() or ''
    if idTable[idKey] then
      return act
    end
    local lbl = type(act.label) == 'string' and act.label:lower() or ''
    if lbl ~= '' then
      for j = 1, #labelPatterns do
        if lbl:find(labelPatterns[j], 1, true) then
          return act
        end
      end
    end
  end
  return nil
end

local function performPagerStep(pager, actionObj, isForward)
  local performed = false
  if actionObj and actionObj.id ~= nil then
    local ok, res = pcall(function()
      return pager:perform(actionObj.id)
    end)
    if ok and res ~= false then
      performed = true
    end
  end
  if not performed then
    local ok, res = pcall(function()
      if isForward then
        return pager:scrollForward()
      else
        return pager:scrollBackward()
      end
    end)
    if ok and res ~= false then
      performed = true
    end
  end
  if not performed then
    if isForward then
      pagerHitEnd = true
      sf.speak('Son bildirimdesiniz.')
    else
      pagerHitStart = true
      sf.speak('İlk bildirimdesiniz.')
    end
    return
  end

  pagerHitStart = false
  pagerHitEnd = false
  sf.sleep(250)
  pcall(function()
    pager:refresh()
  end)
  local newCard = pager:child(1)
  if not newCard then
    return
  end
  local focused = false
  pcall(function()
    focused = newCard:focus()
  end)
  if not focused then
    local tvs = collectDirectTextViews(newCard)
    if #tvs > 0 then
      sf.speak(table.concat(tvs, ', '))
    end
  end
end

local function refreshScreenContext()
  local ok, err = pcall(function()
    local root = sf.screen.root()
    if not root then
      return
    end
    local backIcon = root:find({ contentDescription = 'Geri' })
    if backIcon then
      local title = nil
      local node = backIcon
      for _ = 1, 4 do
        node = node:parent()
        if not node then
          break
        end
        local tvs = node:findAll({ className = 'TextView' }, 10)
        if tvs and #tvs > 0 then
          for i = 1, #tvs do
            local tvText = trim(tvs[i].text)
            if tvText ~= '' then
              title = tvText
              break
            end
          end
          if title then
            break
          end
        end
      end
      cachedTopBarTitle = title
    else
      cachedTopBarTitle = nil
    end

    if cachedTopBarTitle == 'Ajandam' or cachedTopBarTitle == nil then
      local prevIcon = root:find({ contentDescription = 'Önceki' })
      if prevIcon then
        local calFound = nil
        local node = prevIcon
        for _ = 1, 3 do
          node = node:parent()
          if not node then
            break
          end
          local mt, mn, yn = findMonthHeader(node)
          if mt then
            calFound = { title = mt, month = mn, year = yn }
            break
          end
        end
        cachedCalendarMonth = calFound
      else
        cachedCalendarMonth = nil
      end
    else
      cachedCalendarMonth = nil
    end
  end)
  if not ok then
    sf.log.warn('refreshScreenContext hatası: ' .. tostring(err))
  end
end

local function scheduleContextRefresh(delayMs)
  if contextTimerId then
    pcall(sf.clearTimer, contextTimerId)
    contextTimerId = nil
  end
  contextTimerId = sf.setTimeout(function()
    contextTimerId = nil
    refreshScreenContext()
  end, delayMs or 350)
end

-- ============================================================================
-- Dinamik Kurallar (Ayarlara Göre Açılıp Kapatılabilir)
-- ============================================================================

local function addRuleSafe(rule)
  local ok, err = pcall(sf.rules.add, rule)
  if not ok then
    sf.log.warn('Kural eklenemedi: ' .. tostring(err))
  end
end

local function rebuildRules()
  pcall(sf.rules.clear)

  if setting('homeSeeAllLabels') then
    addRuleSafe({
      match = { text = 'Tümünü Gör', clickable = true },
      role = 'button',
    })
  end

  if setting('sectionHeadings') then
    for i = 1, #SECTION_HEADINGS do
      addRuleSafe({
        match = { className = 'TextView', text = SECTION_HEADINGS[i] },
        heading = true,
      })
    end
  end

  if setting('agendaMergeHearing') then
    addRuleSafe({
      match = {
        clickable = true,
        focusable = true,
        has = { contentDescription = 'Takvim Durumu' },
        inside = { clickable = true, focusable = true },
      },
      hide = 'all',
    })
  end

  if setting('agendaCalendarDays') then
    for i = 1, #SHORT_WEEKDAYS do
      addRuleSafe({
        match = {
          className = 'TextView',
          text = SHORT_WEEKDAYS[i],
          clickable = false,
          focusable = false,
        },
        hide = true,
      })
    end
  end

  if setting('agendaSkipDisabledDays') then
    addRuleSafe({
      match = {
        clickable = true,
        enabled = false,
        inside = { role = 'pager' },
      },
      hide = 'all',
    })
  end

  if setting('searchMergeSwitches') then
    addRuleSafe({
      match = { className = 'TextView', matches = '^Dosya Durumu \\(' },
      hide = true,
    })
    addRuleSafe({
      match = { className = 'TextView', matches = '^Taraf ile Arama \\(' },
      hide = true,
    })
    addRuleSafe({
      match = {
        className = 'View',
        clickable = true,
        focusable = true,
        checkable = true,
        field = 'state',
        matches = '^(Açık|Kapalı)$',
      },
      role = 'switch',
    })
  end

  if setting('searchHideSlash') then
    addRuleSafe({
      match = { className = 'TextView', text = '/', clickable = false },
      hide = true,
    })
  end

  if setting('hideFileDetailButton') then
    addRuleSafe({
      match = {
        clickable = true,
        focusable = true,
        has = { text = 'Dosya Detayı' },
        inside = { clickable = true, focusable = true },
      },
      hide = 'all',
    })
  end

  if setting('fileExpandCollapseState') then
    addRuleSafe({
      match = { clickable = true, enabled = false, has = { text = 'Adı' } },
      state = '',
    })
    addRuleSafe({
      match = { clickable = true, enabled = false, has = { text = 'Tipi' } },
      state = '',
    })
  end

  if setting('fileDocumentActions') then
    -- Kural A: Yeni eksiz/devre dışı evrak satırları (enabled = false, focusable = false)
    addRuleSafe({
      match = {
        clickable = true,
        enabled = false,
        inside = { role = 'list' },
        has = { contentDescription = 'Görüntüle' },
      },
      group = true,
      state = '',
      activate = { clickable = true, enabled = true },
    })
    -- Kural B: Ekli/etkin evrak satırları (enabled = true, focusable = true)
    addRuleSafe({
      match = {
        clickable = true,
        focusable = true,
        enabled = true,
        inside = { role = 'list' },
        has = { contentDescription = 'Görüntüle' },
      },
      group = true,
      activate = { clickable = true, inside = { clickable = true } },
    })
  end
end

-- ============================================================================
-- Odak Konuşma Kancası (30 ms bütçe — 0-IPC ön filtreler, tam tarama yok)
-- ============================================================================

local function handleFocus(item, text)
  if not item then
    return nil
  end

  local t = type(text) == 'string' and text or ''

  -- 1. Anasayfa "Tümünü Gör" ayrımı (0 IPC diğer her yerde)
  if setting('homeSeeAllLabels') and item.clickable and trim(item.text) == 'Tümünü Gör' then
    local parent = item:parent()
    local siblings = parent and parent:children()
    if siblings then
      for i = 1, #siblings do
        local st = trim(siblings[i].text)
        if st == 'Bildirimlerim' then
          return sf.text.replace(t, 'Tümünü Gör', 'Tüm bildirimleri gör')
        elseif st == 'Ajandam' then
          return sf.text.replace(t, 'Tümünü Gör', 'Tüm ajandayı gör')
        end
      end
    end
  end

  -- 2. Dosya Sorgula switch açıklamalarını birleştir (0 IPC diğer her yerde)
  if setting('searchMergeSwitches') and item.checkable
    and (item.stateDescription == 'Açık' or item.stateDescription == 'Kapalı')
  then
    local parent = item:parent()
    local siblings = parent and parent:children()
    local idx = findIndexInChildren(siblings, item)
    if idx and idx > 1 then
      local prevText = trim(siblings[idx - 1].text)
      if prevText:match('^Dosya Durumu %(') or prevText:match('^Taraf ile Arama %(') then
        local label = trim(prevText:match('^([^%(]+)') or prevText)
        if label ~= '' then
          return { before = label }
        end
      end
    end
  end

  -- 3. Bildirimlerim satırlarında "Bildirim" ve "Detay" tekrarlarını temizle (0 IPC)
  if setting('notificationsCleanText') and item.clickable and item.focusable
    and t:match('^Bildirim[,%s]') and t:match('[,%s]Detay%s*$')
  then
    local cleaned = trim(t:gsub('^Bildirim%s*,?%s*', ''):gsub('%s*,?%s*Detay%s*$', ''))
    if cleaned ~= '' then
      return cleaned
    end
  end

  -- 4. Anasayfa haftalık ajanda günleri (0 IPC diğer her yerde, eşleşince 1 IPC)
  if (setting('homeAgendaBadges') or setting('homeExpandDayNames'))
    and item.clickable and item.focusable and item.childCount == 2
  then
    local abbr, dayNum = trim(t):match('^(%S+)[,%s]+(%d%d?)')
    local dayInfo = abbr and HOME_DAYS[abbr]
    if dayInfo and dayNum then
      local c2 = item:child(2)
      local hasEvent = c2 and (c2.childCount or 0) >= 2
      local parts = {}
      local useBadges = setting('homeAgendaBadges')
      if useBadges then
        local now = os.date('*t')
        if tonumber(dayNum) == now.day and dayInfo.wday == now.wday then
          parts[#parts + 1] = 'Bugün'
        end
      end
      local dayLabel = setting('homeExpandDayNames') and dayInfo.name or abbr
      parts[#parts + 1] = dayLabel .. ' ' .. dayNum
      if useBadges and hasEvent then
        parts[#parts + 1] = 'etkinlik var'
      end
      return table.concat(parts, ', ')
    end
  end

  -- 5. Ajanda aylık takvim hücreleri (0 IPC — önbellek + os.time)
  if setting('agendaCalendarDays') and item.clickable and item.focusable and item.enabled
    and item.childCount == 2
  then
    local dayStr = trim(t):match('^(%d%d?)$')
    local dayNum = dayStr and tonumber(dayStr)
    if dayNum and dayNum >= 1 and dayNum <= 31 then
      local cal = cachedCalendarMonth
      local p = nil
      if not cal then
        p = item:parent()
        if p and p.role == 'pager' then
          local mt, mn, yn = findMonthHeader(p:parent())
          if mt then
            cal = { title = mt, month = mn, year = yn }
            cachedCalendarMonth = cal
          end
        end
      end
      if cal then
        local okTs, ts = pcall(os.time, { year = cal.year, month = cal.month, day = dayNum, hour = 12 })
        if okTs and ts then
          local wday = os.date('*t', ts).wday
          local weekday = WDAY_TO_TR[wday] or ''
          local parts = { dayStr .. (weekday ~= '' and (' ' .. weekday) or '') }
          local now = os.date('*t')
          if dayNum == now.day and cal.month == now.month and cal.year == now.year then
            parts[#parts + 1] = 'Bugün'
          end
          return table.concat(parts, ', ')
        end
      end
    end
  end

  -- 6. Dosya Detay - Taraf kartındaki gereksiz "devre dışı" temizliği (0 IPC diğer her yerde)
  if setting('fileExpandCollapseState') and item.clickable and not item.enabled
    and (t:find('Adı', 1, true) or t:find('Tipi', 1, true))
  then
    local tvs = collectDirectTextViews(item)
    if #tvs > 0 then
      return { speak = table.concat(tvs, ', ') }
    end
  end

  -- 7. Dosya Detay - Evrak satırı ("Görüntüle" ve "devre dışı" temizliği + popup Genişletildi/Daraltıldı)
  if setting('fileDocumentActions') and item.clickable
    and t:find('Görüntüle', 1, true) and trim(t) ~= 'Görüntüle'
  then
    if not item.enabled then
      local parts = collectDocumentRowText(item)
      if #parts > 0 then
        return { speak = table.concat(parts, ', ') }
      end
    end
    local edited = sf.text.edit(t, { removeParts = { 'Görüntüle' } })
    local cleaned = type(edited) == 'string' and edited or t
    cleaned = trim(cleaned:gsub(',%s*Görüntüle%s*$', ''):gsub('^Görüntüle%s*,%s*', ''))
    if setting('fileExpandCollapseState') then
      local moved, hadToggle = moveToggleWordToEnd(cleaned)
      if hadToggle then
        cleaned = moved
      elseif cleaned:match(',%s*%d+$') then
        local parent = item:parent()
        if parent and parent.role == 'list' then
          cleaned = cleaned .. ', ' .. (isExpandedAccordion(parent, item) and 'Genişletildi' or 'Daraltıldı')
        end
      end
    end
    if cleaned ~= '' and cleaned ~= trim(t) then
      return cleaned
    end
  end

  -- 8a. Dosya Detay - "Tümünü Kapat" / "Tümünü Aç" çift okuma temizliği (0 IPC)
  if setting('fileExpandCollapseState') and item.clickable and item.focusable
    and (t:find('Tümünü Kapat', 1, true) or t:find('Tümünü Aç', 1, true))
  then
    local deduped = t
      :gsub('Tümünü Kapat%s*,%s*Tümünü Kapat', 'Tümünü Kapat')
      :gsub('Tümünü Aç%s*,%s*Tümünü Aç', 'Tümünü Aç')
    if deduped ~= t then
      return deduped
    end
  end

  -- 8b. Dosya Detay - Yeni CELSE "Daralt" / "Genişlet" başlıklarında yer değişikliği (0 IPC)
  if setting('fileExpandCollapseState') and item.clickable and item.focusable then
    local moved, hadToggle = moveToggleWordToEnd(t)
    if hadToggle then
      return moved
    end
  end

  -- 8. Dosya Detay - Akordiyon başlıkları ("Davacı", "Davalı", "Son 20 Evrak", "Tüm Evrak")
  if setting('fileExpandCollapseState') and item.clickable and item.focusable
    and trim(t):match(',%s*%d+$')
  then
    local parent = item:parent()
    if parent and parent.role == 'list' and hasBadgeNumber(item) then
      local state = isExpandedAccordion(parent, item) and 'Genişletildi' or 'Daraltıldı'
      return { after = state }
    end
  end

  -- 9. Duruşma Takip Listesi özet okuma (0 IPC diğer tüm ekranlarda)
  if setting('hearingTrackCompact') and cachedTopBarTitle == 'Duruşma Takip Listesi'
    and item.clickable and item.focusable
    and t:find('İşlem', 1, true) and t:find('Sonuç', 1, true)
  then
    local info = parseHearingCard(item)
    if not info then
      return nil
    end
    if info.sonuc == nil and info.saat == nil and info.tur == nil then
      return nil
    end
    local parts = {}
    if info.isMine then
      parts[#parts + 1] = 'Benim duruşmam'
    end
    if info.sonuc and info.sonuc ~= '' then
      parts[#parts + 1] = info.sonuc
    end
    if info.saat and info.saat ~= '' then
      parts[#parts + 1] = info.saat
    end
    if info.tur and info.tur ~= '' then
      parts[#parts + 1] = info.tur
    end
    if info.esas and info.esas ~= '' then
      parts[#parts + 1] = info.esas
    end
    if #parts > 0 then
      return table.concat(parts, ', ')
    end
  end

  return nil
end

sf.onFocus(function(item, text)
  local ok, res = pcall(handleFocus, item, text)
  if ok then
    return res
  end
  sf.log.warn('onFocus hatası: ' .. tostring(res))
  return nil
end)

-- ============================================================================
-- Öğe Eylemleri Kancası (50 ms bütçe)
-- ============================================================================

local function handleActions(item)
  if not item then
    return nil
  end

  local actions = {}
  local parent = item:parent()

  -- 1. Anasayfa bildirim kartı pager eylemleri (Önceki/Sonraki bildirim)
  if setting('homeNotificationPager') and item.clickable and item.focusable
    and parent and parent.role == 'pager' and parent.scrollable
  then
    local pChildren = parent:children()
    if pChildren and #pChildren <= 3 then
      local pActs = parent.actions
      local canPrev, canNext, limitSource = detectPagerLimits(parent, item)
      if not loggedPagerActions then
        loggedPagerActions = true
        local summary = {}
        if pActs then
          for i = 1, #pActs do
            summary[#summary + 1] = tostring(pActs[i].id) .. ':' .. tostring(pActs[i].label)
          end
        end
        local col = parent.collection
        local ci = item.collectionItem
        local colStr = col and (tostring(col.rows) .. 'x' .. tostring(col.columns)) or 'nil'
        local ciStr = ci and (tostring(ci.row) .. ',' .. tostring(ci.column)) or 'nil'
        local dots = collectPagerDots(parent)
        local dotWidths = {}
        for i = 1, #dots do
          local b = dots[i].bounds
          dotWidths[#dotWidths + 1] = b and tostring(b.right - b.left) or '0'
        end
        local scrStr = pagerScrollState
          and (tostring(pagerScrollState.from) .. '-' .. tostring(pagerScrollState.to) .. '/' .. tostring(pagerScrollState.count))
          or 'nil'
        sf.log(
          'Anasayfa pager: actions=[' .. table.concat(summary, ', ')
          .. '] col=' .. colStr .. ' ci=' .. ciStr
          .. ' dotW=[' .. table.concat(dotWidths, ',') .. ']'
          .. ' scroll=' .. scrStr
          .. ' src=' .. limitSource
          .. ' prev=' .. tostring(canPrev) .. ' next=' .. tostring(canNext)
        )
      end

      local fwd = matchActionDirection(pActs, FORWARD_ACTION_IDS, { 'ileri', 'sağa', 'forward', 'right' })
      local bwd = matchActionDirection(pActs, BACKWARD_ACTION_IDS, { 'geri', 'sola', 'backward', 'left' })
      if bwd and canPrev then
        actions[#actions + 1] = {
          title = 'Önceki bildirim',
          first = true,
          run = function()
            performPagerStep(parent, bwd, false)
          end,
        }
      end
      if fwd and canNext then
        actions[#actions + 1] = {
          title = 'Sonraki bildirim',
          first = true,
          run = function()
            performPagerStep(parent, fwd, true)
          end,
        }
      end
    end
  end

  -- 2. Bildirimlerim: Okundu / Okunmadı kaydırma eylemleri
  if setting('notificationsActions') and isNotificationListRow(item, parent) then
    actions[#actions + 1] = {
      title = 'Okundu olarak işaretle',
      first = true,
      run = function(it)
        local b = it and it.bounds or item.bounds
        if not b then
          return
        end
        local w = b.right - b.left
        local pad = math.max(math.floor(w * 0.18), 80)
        local y = math.floor((b.top + b.bottom) / 2)
        local xLeft = b.left + pad
        local xRight = b.right - pad
        if xRight <= xLeft then
          return
        end
        local ok = pcall(sf.touch.swipe, xRight, y, xLeft, y, 300)
        if ok then
          sf.speak('Okundu olarak işaretlendi')
        else
          sf.speak('Kaydırma hareketi gerçekleştirilemedi')
        end
      end,
    }
    actions[#actions + 1] = {
      title = 'Okunmadı olarak işaretle',
      first = true,
      run = function(it)
        local b = it and it.bounds or item.bounds
        if not b then
          return
        end
        local w = b.right - b.left
        local pad = math.max(math.floor(w * 0.18), 80)
        local y = math.floor((b.top + b.bottom) / 2)
        local xLeft = b.left + pad
        local xRight = b.right - pad
        if xRight <= xLeft then
          return
        end
        local ok = pcall(sf.touch.swipe, xLeft, y, xRight, y, 300)
        if ok then
          sf.speak('Okunmadı olarak işaretlendi')
        else
          sf.speak('Kaydırma hareketi gerçekleştirilemedi')
        end
      end,
    }
  end

  -- 3. Ajanda duruşma satırı: Takvim Durumu eylemi
  if setting('agendaMergeHearing') and item.clickable and item.focusable
    and item:find({ contentDescription = 'Takvim Durumu' }) ~= nil
  then
    actions[#actions + 1] = {
      title = 'Takvim Durumu',
      first = true,
      run = function(it)
        local icon = it:find({ contentDescription = 'Takvim Durumu' })
        if not icon then
          return
        end
        local node = icon
        for _ = 1, 3 do
          if node.clickable then
            node:click()
            return
          end
          node = node:parent()
          if not node then
            break
          end
        end
      end,
    }
  end

  -- 4. Ajanda aylık takvim hücresi: Önceki ay / Sonraki ay eylemleri
  if setting('agendaCalendarDays') and item.clickable and item.focusable and item.enabled
    and parent and parent.role == 'pager'
  then
    local siblings = parent:children()
    if siblings and #siblings >= 28 then
      local calContainer = parent:parent()
      if findCalendarNavButton(calContainer, 'Önceki') then
        actions[#actions + 1] = {
          title = 'Önceki ay',
          run = function()
            local btn = findCalendarNavButton(calContainer, 'Önceki')
            if btn then
              btn:click()
              sf.sleep(250)
              refreshScreenContext()
              local newTitle = findMonthHeader(calContainer)
              if newTitle then
                sf.speak(newTitle)
              end
            end
          end,
        }
      end
      if findCalendarNavButton(calContainer, 'Sonraki') then
        actions[#actions + 1] = {
          title = 'Sonraki ay',
          run = function()
            local btn = findCalendarNavButton(calContainer, 'Sonraki')
            if btn then
              btn:click()
              sf.sleep(250)
              refreshScreenContext()
              local newTitle = findMonthHeader(calContainer)
              if newTitle then
                sf.speak(newTitle)
              end
            end
          end,
        }
      end
    end
  end

  -- 5. Dosya Detay: Evrak satırlarında "Evrakı görüntüle" ve ekli evraklarda "Ekleri göster" / "Ekleri gizle"
  if setting('fileDocumentActions') and item.clickable
    and item:find({ contentDescription = 'Görüntüle' }) ~= nil
    and item:find({ className = 'TextView' }) ~= nil
  then
    actions[#actions + 1] = {
      title = 'Evrakı görüntüle',
      first = true,
      run = function(it)
        local btn = findViewButton(it)
        if btn then
          btn:click()
        end
      end,
    }
    if hasBadgeNumber(item) then
      local expanded = false
      if item:find({ contentDescription = 'Daralt' }) ~= nil then
        expanded = true
      elseif item:find({ contentDescription = 'Genişlet' }) ~= nil then
        expanded = false
      elseif parent and parent.role == 'list' then
        expanded = isExpandedAccordion(parent, item)
      end
      actions[#actions + 1] = {
        title = expanded and 'Ekleri gizle' or 'Ekleri göster',
        first = true,
        run = function(it)
          it:click()
        end,
      }
    end
  end

  -- 6. Duruşma Takip Listesi ve Duruşmalarım ortak başlık kontrolü
  if item.clickable and item.focusable and parent and parent.role == 'list' then
    local topTitle = getTopBarTitle(parent)

    if setting('hearingTrackCompact') and topTitle == 'Duruşma Takip Listesi' then
      actions[#actions + 1] = {
        title = 'Tüm ayrıntıları oku',
        run = function(it)
          local tvs = collectDirectTextViews(it)
          if #tvs > 0 then
            sf.speak(table.concat(tvs, ', '))
          end
        end,
      }
      actions[#actions + 1] = {
        title = 'Listeyi yenile',
        run = function()
          clickTopBarButton(parent, 'Yenile')
        end,
      }
    elseif setting('myHearingsActions') and topTitle == 'Duruşmalarım' then
      local children = item:children()
      if children then
        for i = 1, #children do
          local child = children[i]
          if child.clickable then
            local tv = child:find({ className = 'TextView' })
            local btnText = tv and trim(tv.text) or ''
            if btnText ~= '' and btnText ~= 'Dosya Detayı' then
              local targetBtn = child
              actions[#actions + 1] = {
                title = btnText,
                first = true,
                run = function()
                  targetBtn:click()
                end,
              }
            end
          end
        end
      end
      actions[#actions + 1] = {
        title = 'Listeyi yenile',
        run = function()
          clickTopBarButton(parent, 'Yenile')
        end,
      }
    end
  end

  if #actions == 0 then
    return nil
  end
  return actions
end

sf.onActions(function(item)
  local ok, res = pcall(handleActions, item)
  if ok then
    return res
  end
  sf.log.warn('onActions hatası: ' .. tostring(res))
  return nil
end)

-- ============================================================================
-- Başlatma ve Ayar Değişikliği Dinleyicisi
-- ============================================================================

sf.onScroll(function(e)
  pcall(function()
    if e and e.node and e.node.role == 'pager' and #(e.node:children() or {}) <= 3 then
      pagerScrollState = {
        from = e.from,
        to = e.to,
        count = e.count,
        scrollX = e.scrollX,
      }
      pagerHitStart = false
      pagerHitEnd = false
      if not loggedPagerScroll then
        loggedPagerScroll = true
        sf.log(
          'Anasayfa pager onScroll: from=' .. tostring(e.from)
          .. ' to=' .. tostring(e.to)
          .. ' count=' .. tostring(e.count)
          .. ' scrollX=' .. tostring(e.scrollX)
        )
      end
    end
  end)
end)

sf.onAppEnter(function()
  pagerHitStart = false
  pagerHitEnd = false
  scheduleContextRefresh(250)
end)

sf.onWindowChange(function()
  pagerHitStart = false
  pagerHitEnd = false
  scheduleContextRefresh(250)
end)

sf.onClick(function()
  scheduleContextRefresh(350)
end)

sf.onSettingChange(function()
  rebuildRules()
end)

rebuildRules()
scheduleContextRefresh(200)
sf.log('CELSE Geliştirmeleri v' .. sf.manifest().version .. ' yüklendi')
