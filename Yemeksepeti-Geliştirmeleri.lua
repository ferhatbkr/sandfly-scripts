-- Yemeksepeti Geliştirmeleri — SandFly Lua Script (Script API v8)
-- Author: Ferhat
-- Package: com.inovel.app.yemeksepeti

local manifest = {
  id = 'ferhat.yemeksepeti-gelistirmeleri',
  name = 'Yemeksepeti Geliştirmeleri',
  author = 'Ferhat',
  version = '1.0.0',
  minApiVersion = 6,
  testedApiVersion = 8,
  homepage = 'https://github.com/ferhatbkr/sandfly-scripts',
  description = 'Yemeksepeti uygulaması için erişilebilirlik geliştirmeleri: etiketsiz ve hatalı düğme düzeltmeleri, restoran kartı özetleme, ürün seçeneklerini doğru sırada tek satırda okuma, tekrarlı öğe ve gürültü sadeleştirme ile bölüm başlıkları. Tüm özellikler ayarlardan açılıp kapatılabilir.',
  apps = { 'com.inovel.app.yemeksepeti' },
  permissions = { 'screen', 'speech' },
  settings = {
    {
      key = 'fixLabels',
      type = 'switch',
      title = 'Etiketsiz ve hatalı düğmeleri düzelt',
      default = true,
    },
    {
      key = 'groupRestaurantCards',
      type = 'switch',
      title = 'Restoran kartlarını tek parça özetle',
      default = true,
    },
    {
      key = 'groupProductOptions',
      type = 'switch',
      title = 'Ürün seçeneklerini tek satırda ve doğru sırada oku',
      default = true,
    },
    {
      key = 'cleanClutter',
      type = 'switch',
      title = 'Tekrarlayan öğeleri ve ekran gürültüsünü sadeleştir',
      default = true,
    },
    {
      key = 'sectionHeadings',
      type = 'switch',
      title = 'Kategori ve bölüm başlıklarını başlık olarak işaretle',
      default = true,
    },
  },
}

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

local function shortId(node)
  if not node or type(node.id) ~= 'string' or node.id == '' then
    return ''
  end
  return (node.id:gsub('^.*:id/', ''))
end

local function nodeText(node)
  if not node then
    return ''
  end
  local d = trim(node.contentDescription)
  if d ~= '' then
    return d
  end
  return trim(node.text)
end

local function isPriceTier(t)
  return t == '₺' or t == '₺₺' or t == '₺₺₺' or t == '₺₺₺₺'
end

local function isPriceDelta(t)
  if t:match('^[%+%-]%s*%d') then
    return true
  end
  if t:match('%d') and t:match('TL%s*$') then
    return true
  end
  return false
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

local function addUnique(list, seen, value)
  local v = trim(value)
  if v == '' then
    return
  end
  local key = v:lower()
  if seen[key] then
    return
  end
  seen[key] = true
  list[#list + 1] = v
end

-- ============================================================================
-- Bildirimsel Kurallar (Ayarlara Göre Dinamik Yenilenir)
-- ============================================================================

local function addRuleSafe(rule)
  local ok, err = pcall(sf.rules.add, rule)
  if not ok then
    sf.log.warn('Kural eklenemedi: ' .. tostring(err))
  end
end

local function rebuildRules()
  pcall(sf.rules.clear)

  if setting('fixLabels') then
    addRuleSafe({
      id = 'HomeHeaderFavIcon',
      label = 'Favoriler',
      role = 'button',
    })
    addRuleSafe({
      id = 'FAVORITE_ICON',
      label = 'Favori',
      role = 'button',
    })
    addRuleSafe({
      match = { contentDescription = 'Dismiss popup window' },
      label = 'Kapat',
      role = 'button',
    })
    addRuleSafe({
      match = { contentDescription = 'ürün ürününü 1 adet artır' },
      label = 'Adet artır',
    })
    addRuleSafe({
      match = { contentDescription = 'ürün ürününü 1 adet azalt' },
      label = 'Adet azalt',
    })
    addRuleSafe({
      match = { contentDescription = 'ürün ürününü sepetten kaldır' },
      label = 'Sepetten kaldır',
    })
    addRuleSafe({
      id = 'add_favorite_button',
      match = { contentDescription = 'FAVORİLERE EKLE' },
      label = 'Favorilere ekle',
    })
  end

  if setting('groupRestaurantCards') then
    addRuleSafe({
      match = {
        id = 'TILE',
        clickable = true,
        has = { id = 'TILE_INFO' },
      },
      group = true,
    })
  end

  if setting('groupProductOptions') then
    addRuleSafe({
      match = {
        id = 'option_container',
        clickable = true,
      },
      group = true,
    })
    addRuleSafe({
      match = {
        clickable = true,
        has = { id = 'cross-sell-cim-item-name-tag' },
      },
      group = true,
    })
  end

  if setting('cleanClutter') then
    addRuleSafe({
      id = 'search_bar',
      group = true,
      read = { { from = { className = 'TextView' } } },
      role = 'search',
    })
    addRuleSafe({
      match = {
        parentId = 'HomeSearchBar',
        clickable = true,
      },
      group = true,
      read = { { from = { className = 'TextView' } } },
      role = 'search',
    })
    addRuleSafe({
      match = {
        className = 'TextView',
        text = '·',
        inside = { id = 'CardRatingTestTag' },
      },
      hide = true,
    })
    addRuleSafe({
      match = {
        className = 'TextView',
        inside = { id = 'CALLOUT' },
      },
      hide = true,
    })
    addRuleSafe({
      id = 'bottom-sheet-v2-timer-container',
      group = true,
    })
  end

  if setting('sectionHeadings') then
    addRuleSafe({
      id = 'category_name',
      heading = true,
    })
    addRuleSafe({
      id = 'SECTION_TITLE_TEXT',
      heading = true,
    })
    addRuleSafe({
      id = 'cross-sell-cim-title-tag',
      heading = true,
    })
  end
end

-- ============================================================================
-- Odak Biçimlendirme (onFocus — hızlı ve salt-okunur)
-- ============================================================================

local function formatOptionRow(item)
  local children = item:children()
  if not children or #children == 0 then
    return nil
  end

  local names = {}
  local prices = {}
  local state = nil

  for i = 1, #children do
    local c = children[i]
    local cId = shortId(c)
    if c.checkable or cId == 'option_radiobutton' or cId == 'option_checkbox' then
      local sd = trim(c.stateDescription)
      if sd ~= '' then
        state = sd
      else
        state = c.checked and 'Seçili' or 'Seçili değil'
      end
    elseif isTextView(c) then
      local t = trim(c.text)
      if t ~= '' then
        if isPriceDelta(t) then
          prices[#prices + 1] = t
        else
          names[#names + 1] = t
        end
      end
    end
  end

  if #names == 0 then
    return nil
  end

  local parts = {}
  for i = 1, #names do
    parts[#parts + 1] = names[i]
  end
  for i = 1, #prices do
    parts[#parts + 1] = prices[i]
  end
  if state and state ~= '' then
    parts[#parts + 1] = state
  end
  return table.concat(parts, ', ')
end

local function formatRestaurantCard(item)
  local info = item:find({ id = 'TILE_INFO' })
  if not info then
    return nil
  end

  local titleNode = info:find({ id = 'TITLE' })
  local title = nodeText(titleNode)
  if title == '' then
    return nil
  end

  local parts = {}
  local seen = {}
  addUnique(parts, seen, title)

  local ratingNode = info:find({ id = 'RATING' })
  local rating = nodeText(ratingNode)
  if rating ~= '' then
    rating = rating:gsub('^5 üzerinden%s+', '')
    addUnique(parts, seen, rating)
  end

  local infoChildren = info:children()
  if infoChildren then
    for i = 1, #infoChildren do
      local c = infoChildren[i]
      if isTextView(c) and shortId(c) ~= 'TITLE' then
        local t = trim(c.text)
        if t ~= '' and not isPriceTier(t) then
          if t == 'Ücretsiz' then
            t = 'Ücretsiz teslimat'
          end
          addUnique(parts, seen, t)
        end
      end
    end
  end

  local primaryTags = item:findAll({ id = 'PRIMARY_TAG_SMALL' }, 4)
  if primaryTags then
    for i = 1, #primaryTags do
      local tagText = nodeText(primaryTags[i])
      if tagText ~= '' and not tagText:match('^%+%d+$') then
        addUnique(parts, seen, tagText)
      end
    end
  end

  local callout = item:find({ id = 'CALLOUT' })
  if callout then
    local calloutChildren = callout:children()
    if calloutChildren then
      for i = 1, #calloutChildren do
        local ct = nodeText(calloutChildren[i])
        if ct ~= '' and not ct:match('^%+%d+$') then
          local beforeLen = #parts
          addUnique(parts, seen, ct)
          if #parts > beforeLen then
            break
          end
        end
      end
    end
  end

  local secondaryTag = item:find({ id = 'SECONDARY_TRAILING_TAG' })
  if secondaryTag then
    local st = nodeText(secondaryTag)
    if st ~= '' and not st:match('^%+%d+$') then
      addUnique(parts, seen, st)
    end
  end

  return table.concat(parts, ', ')
end

sf.onFocus(function(item, text)
  if not item then
    return nil
  end

  local sid = shortId(item)

  if setting('fixLabels') then
    if item.clickable and trim(item.text) == '' and trim(item.contentDescription) == '' then
      local p = item:parent()
      if p and shortId(p) == 'add_to_cart_container' then
        return 'Sepete ekle, zorunlu seçimleri tamamlayın, düğme'
      end
    end

    if sid == 'dish_rating_tag' then
      local raw = nodeText(item)
      if raw == '' and type(text) == 'string' then
        raw = trim(text)
      end
      local pct = raw:match('^(%d+)%%$')
      if pct then
        return '%' .. pct .. ' beğeni'
      end
    end

    if type(text) == 'string' and text:find('Initially:', 1, true) then
      return (text:gsub('Initially:', 'Eski fiyat:'))
    end
  end

  if setting('groupProductOptions') and sid == 'option_container' then
    local ok, formatted = pcall(formatOptionRow, item)
    if ok and formatted then
      return formatted
    end
  end

  if setting('groupRestaurantCards') and sid == 'TILE' then
    local ok, formatted = pcall(formatRestaurantCard, item)
    if ok and formatted then
      return formatted
    end
  end

  return nil
end)

sf.onSettingChange(function()
  rebuildRules()
end)

rebuildRules()
