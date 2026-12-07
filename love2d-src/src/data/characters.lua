-- Canon-verified Romi, 6 Royal Teeniepings, and Princess Transformation Forms

local M = {}

M.ROMI_BASE = {
    id = "base",
    princessName = "로미",
    title = "이모션 왕국의 공주",
    sprite = "assets/images/romi_base.png",
    dressMain = { 1.00, 0.56, 0.76 },
    dressSub = { 1.00, 0.88, 0.94 },
    auraColor = { 1.00, 0.72, 0.86 },
    skillId = nil,
    skillName = "변신 준비 완료!",
    skillDesc = "티니핑과 함께 프린세스로 변신하면 특별한 한글 마법 스킬을 쓸 수 있어요!"
}

M.TEENIEPINGS = {
    {
        id = "hachu",
        name = "하츄핑",
        tag = "사랑의 로열 티니핑",
        sprite = "assets/images/tp_hachu.png",
        main = { 1.00, 0.42, 0.66 },
        accent = { 1.00, 0.84, 0.92 },
        line = "사랑해 츄! 나랑 프린세스 하트로 변신해서 한글 놀이 하자 츄!",
        princess = {
            id = "heart",
            princessName = "프린세스 하트",
            title = "사랑의 프린세스",
            catchphrase = "마음을 여는 사랑의 빛! 프린세스 하트 변신!",
            sprite = "assets/images/princess_heart.png",
            dressMain = { 1.00, 0.38, 0.65 },
            dressSub = { 1.00, 0.86, 0.94 },
            auraColor = { 1.00, 0.52, 0.78 },
            skillId = "hint_glow",
            skillName = "하트 힌트 마법",
            skillDesc = "퍼즐에서 마법 버튼을 누르면 정답 카드가 분홍 하트로 반짝여요!"
        }
    },
    {
        id = "baro",
        name = "바로핑",
        tag = "올바름의 로열 티니핑",
        sprite = "assets/images/tp_baro.png",
        main = { 0.34, 0.74, 1.00 },
        accent = { 0.86, 0.95, 1.00 },
        line = "바로바로! 글자를 아주 바르고 예쁘게 써 보자 바로!",
        princess = {
            id = "cloudia",
            princessName = "프린세스 클라우디아",
            title = "올바름의 프린세스",
            catchphrase = "맑고 바른 구름의 힘! 프린세스 클라우디아!",
            sprite = "assets/images/princess_cloudia.png",
            dressMain = { 0.30, 0.68, 0.98 },
            dressSub = { 0.88, 0.96, 1.00 },
            auraColor = { 0.46, 0.82, 1.00 },
            skillId = "trace_bloom",
            skillName = "구름 반짝 가이드",
            skillDesc = "한글 따라 쓰기에서 반짝이 힌트가 글자 모양을 환하게 비춰 줘요!"
        }
    },
    {
        id = "aja",
        name = "아자핑",
        tag = "용기의 로열 티니핑",
        sprite = "assets/images/tp_aja.png",
        main = { 1.00, 0.74, 0.16 },
        accent = { 1.00, 0.95, 0.72 },
        line = "아자아자! 용기를 내서 한글을 척척 맞춰 보자 아자!",
        princess = {
            id = "star",
            princessName = "프린세스 스타",
            title = "용기의 프린세스",
            catchphrase = "반짝이는 용기의 별! 프린세스 스타!",
            sprite = "assets/images/princess_star.png",
            dressMain = { 1.00, 0.72, 0.14 },
            dressSub = { 1.00, 0.95, 0.76 },
            auraColor = { 1.00, 0.84, 0.32 },
            skillId = "double_star",
            skillName = "스타 보너스 x2",
            skillDesc = "문제를 맞출 때마다 반짝이는 별을 2개씩 받아 더 빨리 캐치해요!"
        }
    },
    {
        id = "chacha",
        name = "차차핑",
        tag = "희망의 로열 티니핑",
        sprite = "assets/images/tp_chacha.png",
        main = { 0.34, 0.80, 0.42 },
        accent = { 0.86, 0.98, 0.84 },
        line = "차차~ 희망의 네잎클로버가 한글 마법을 도와줄게 차차!",
        princess = {
            id = "clover",
            princessName = "프린세스 클로버",
            title = "희망의 프린세스",
            catchphrase = "행운의 네잎클로버! 프린세스 클로버!",
            sprite = "assets/images/princess_clover.png",
            dressMain = { 0.28, 0.78, 0.44 },
            dressSub = { 0.88, 0.98, 0.88 },
            auraColor = { 0.48, 0.90, 0.58 },
            skillId = "remove_wrong",
            skillName = "클로버 행운 마법",
            skillDesc = "마법 버튼을 누르면 헷갈리는 오답 카드를 뿅 없애 줘요!"
        }
    },
    {
        id = "lala",
        name = "라라핑",
        tag = "즐거움의 로열 티니핑",
        sprite = "assets/images/tp_lala.png",
        main = { 0.64, 0.46, 1.00 },
        accent = { 0.92, 0.86, 1.00 },
        line = "라라라~ 신나는 노래처럼 한글을 맞춰 보자 라라!",
        princess = {
            id = "melody",
            princessName = "프린세스 멜로디",
            title = "즐거움의 프린세스",
            catchphrase = "울려 퍼지는 마법 선율! 프린세스 멜로디!",
            sprite = "assets/images/princess_melody.png",
            dressMain = { 0.60, 0.42, 0.98 },
            dressSub = { 0.93, 0.88, 1.00 },
            auraColor = { 0.74, 0.56, 1.00 },
            skillId = "hint_glow",
            skillName = "멜로디 힌트 마법",
            skillDesc = "오르골 소리와 함께 정답 글자 카드를 반짝 알려줘요!"
        }
    },
    {
        id = "happing",
        name = "해핑",
        tag = "행복의 로열 티니핑",
        sprite = "assets/images/tp_happing.png",
        main = { 0.98, 0.34, 0.28 },
        accent = { 1.00, 0.92, 0.72 },
        line = "해피해피! 따스한 햇살처럼 행복한 한글 놀이 해핑!",
        princess = {
            id = "sunshine",
            princessName = "프린세스 선샤인",
            title = "행복의 프린세스",
            catchphrase = "눈부신 행복의 햇살! 프린세스 선샤인!",
            sprite = "assets/images/princess_sunshine.png",
            dressMain = { 0.96, 0.30, 0.24 },
            dressSub = { 1.00, 0.93, 0.72 },
            auraColor = { 1.00, 0.64, 0.28 },
            skillId = "rainbow_pen",
            skillName = "햇살 무지개 펜",
            skillDesc = "따라 쓰기에서 반짝이는 무지개 햇살 펜을 바로 사용해요!"
        }
    }
}

function M.getById(id)
    for _, tp in ipairs(M.TEENIEPINGS) do
        if tp.id == id then return tp end
    end
    return M.TEENIEPINGS[1]
end

return M
