-- Hangul Unicode composition & 3-stage curriculum data
local utf8 = require("utf8")

local M = {}

M.CHO_LIST = {"ㄱ","ㄲ","ㄴ","ㄷ","ㄸ","ㄹ","ㅁ","ㅂ","ㅃ","ㅅ","ㅆ","ㅇ","ㅈ","ㅉ","ㅊ","ㅋ","ㅌ","ㅍ","ㅎ"}
M.JUNG_LIST = {"ㅏ","ㅐ","ㅑ","ㅒ","ㅓ","ㅔ","ㅕ","ㅖ","ㅗ","ㅘ","ㅙ","ㅚ","ㅛ","ㅜ","ㅝ","ㅞ","ㅟ","ㅠ","ㅡ","ㅢ","ㅣ"}
M.JONG_LIST = {"","ㄱ","ㄲ","ㄳ","ㄴ","ㄵ","ㄶ","ㄷ","ㄹ","ㄺ","ㄻ","ㄼ","ㄽ","ㄾ","ㄿ","ㅀ","ㅁ","ㅂ","ㅄ","ㅅ","ㅆ","ㅇ","ㅈ","ㅊ","ㅋ","ㅌ","ㅍ","ㅎ"}

M.BASIC_CONSONANTS = {"ㄱ","ㄴ","ㄷ","ㄹ","ㅁ","ㅂ","ㅅ","ㅇ","ㅈ","ㅊ","ㅋ","ㅌ","ㅍ","ㅎ"}
M.BASIC_VOWELS = {"ㅏ","ㅑ","ㅓ","ㅕ","ㅗ","ㅛ","ㅜ","ㅠ","ㅡ","ㅣ"}
M.LAB_JONGS = {"","ㄱ","ㄴ","ㄹ","ㅁ","ㅂ","ㅅ","ㅇ"}

M.JAMO_NAMES = {
    ["ㄱ"]="기역 (그)", ["ㄴ"]="니은 (느)", ["ㄷ"]="디귿 (드)", ["ㄹ"]="리을 (르)",
    ["ㅁ"]="미음 (므)", ["ㅂ"]="비읍 (브)", ["ㅅ"]="시옷 (스)", ["ㅇ"]="이응 (으)",
    ["ㅈ"]="지읒 (즈)", ["ㅊ"]="치읓 (츠)", ["ㅋ"]="키읔 (크)", ["ㅌ"]="티읕 (트)",
    ["ㅍ"]="피읖 (프)", ["ㅎ"]="히읗 (흐)",
    ["ㅏ"]="아", ["ㅑ"]="야", ["ㅓ"]="어", ["ㅕ"]="여", ["ㅗ"]="오",
    ["ㅛ"]="요", ["ㅜ"]="우", ["ㅠ"]="유", ["ㅡ"]="으", ["ㅣ"]="이"
}

M.STAGE1_CHARS = {
    "ㄱ","ㄴ","ㄷ","ㄹ","ㅁ","ㅂ","ㅅ","ㅇ","ㅈ","ㅊ","ㅋ","ㅌ","ㅍ","ㅎ",
    "ㅏ","ㅑ","ㅓ","ㅕ","ㅗ","ㅛ","ㅜ","ㅠ","ㅡ","ㅣ"
}

M.STAGE2_MISSIONS = {
    { target = "가", cho = "ㄱ", jung = "ㅏ", hint = "가방의 '가'" },
    { target = "나", cho = "ㄴ", jung = "ㅏ", hint = "나비의 '나'" },
    { target = "다", cho = "ㄷ", jung = "ㅏ", hint = "다람쥐의 '다'" },
    { target = "라", cho = "ㄹ", jung = "ㅏ", hint = "라라핑의 '라'" },
    { target = "마", cho = "ㅁ", jung = "ㅏ", hint = "마법의 '마'" },
    { target = "바", cho = "ㅂ", jung = "ㅏ", hint = "바나나의 '바'" },
    { target = "사", cho = "ㅅ", jung = "ㅏ", hint = "사과의 '사'" },
    { target = "아", cho = "ㅇ", jung = "ㅏ", hint = "아자핑의 '아'" },
    { target = "자", cho = "ㅈ", jung = "ㅏ", hint = "자동차의 '자'" },
    { target = "차", cho = "ㅊ", jung = "ㅏ", hint = "차차핑의 '차'" },
    { target = "하", cho = "ㅎ", jung = "ㅏ", hint = "하츄핑의 '하'" },
    { target = "츄", cho = "ㅊ", jung = "ㅠ", hint = "하츄핑의 '츄'" },
    { target = "로", cho = "ㄹ", jung = "ㅗ", hint = "로미의 '로'" },
    { target = "미", cho = "ㅁ", jung = "ㅣ", hint = "로미의 '미'" },
    { target = "고", cho = "ㄱ", jung = "ㅗ", hint = "고양이의 '고'" },
    { target = "보", cho = "ㅂ", jung = "ㅗ", hint = "보석의 '보'" },
    { target = "우", cho = "ㅇ", jung = "ㅜ", hint = "우산의 '우'" },
    { target = "조", cho = "ㅈ", jung = "ㅗ", hint = "조아핑의 '조'" }
}

M.STAGE3_WORDS = {
    { word = "로미",   voiceKey = "w_1",  hint = "티니핑을 캐치하는 예쁜 공주님", badge = "공주" },
    { word = "하츄핑", voiceKey = "w_2",  hint = "사랑을 전하는 분홍빛 티니핑",   badge = "사랑" },
    { word = "사과",   voiceKey = "w_3",  hint = "빨갛고 아삭아삭 달콤한 과일",   badge = "과일" },
    { word = "나비",   voiceKey = "w_4",  hint = "꽃밭에서 팔랑팔랑 날아다녀요",  badge = "곤충" },
    { word = "바나나", voiceKey = "w_5",  hint = "노랗고 길쭉한 원숭이 간식",     badge = "과일" },
    { word = "토끼",   voiceKey = "w_6",  hint = "귀가 길고 깡총깡총 뛰어요",     badge = "동물" },
    { word = "우산",   voiceKey = "w_7",  hint = "비가 주룩주룩 올 때 써요",      badge = "날씨" },
    { word = "구름",   voiceKey = "w_8",  hint = "파란 하늘에 둥실둥실 떠요",     badge = "하늘" },
    { word = "별님",   voiceKey = "w_9",  hint = "밤하늘에 반짝반짝 빛나요",      badge = "하늘" },
    { word = "무지개", voiceKey = "w_10", hint = "비 온 뒤 일곱 빛깔 예쁜 다리",  badge = "하늘" },
    { word = "사랑",   voiceKey = "w_11", hint = "프린세스 하트가 가장 소중히 여겨요", badge = "마음" },
    { word = "변신",   voiceKey = "w_12", hint = "로미가 프린세스로 짜잔!",       badge = "마법" }
}

local function indexOf(tbl, val)
    for i, v in ipairs(tbl) do
        if v == val then return i end
    end
    return nil
end

function M.compose(cho, jung, jong)
    local ci = indexOf(M.CHO_LIST, cho)
    local ji = indexOf(M.JUNG_LIST, jung)
    local fi = indexOf(M.JONG_LIST, jong or "")
    if not ci or not ji or not fi then return "" end
    local code = 0xAC00 + ((ci - 1) * 21 * 28) + ((ji - 1) * 28) + (fi - 1)
    return utf8.char(code)
end

function M.splitChars(str)
    local out = {}
    for _, c in utf8.codes(str) do
        table.insert(out, utf8.char(c))
    end
    return out
end

function M.shuffle(tbl)
    local copy = {}
    for i = 1, #tbl do copy[i] = tbl[i] end
    for i = #copy, 2, -1 do
        local j = love.math.random(1, i)
        copy[i], copy[j] = copy[j], copy[i]
    end
    return copy
end

function M.pickRandom(tbl)
    return tbl[love.math.random(1, #tbl)]
end

function M.isVowel(ch)
    return indexOf(M.BASIC_VOWELS, ch) ~= nil
end

return M
