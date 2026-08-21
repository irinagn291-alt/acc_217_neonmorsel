# NeonMorsel

Калорийный аркадный дневник: TODAY / SEARCH / SCAN / DETAIL / ASSIGN. Локально, без аккаунта и без web-gate.

- Bundle ID: `com.neonmorsel.arcade`
- iOS 17+, iPhone portrait, Swift 6.2
- MVVM + Combine + UIKit Storyboards + hamburger
- Префикс `NMR*`, папки по фичам
- Core Data: `NMRMealStore`
- SPM: [apple/swift-collections](https://github.com/apple/swift-collections) (`OrderedCollections`)
- Шрифт: Nunito (SIL OFL 1.1) в `NeonMorsel/Resources/Fonts/Nunito/` + `LICENSE`
- Слоты: STAGE 1 / STAGE 2 / BOSS / BONUS (BONUS только в EATEN)
- Цели по умолчанию: 2150 / 92 / 248 / 71
- Горизонт плана: streak-календарь (~28 дней)
- Симулятор: демо-данные один раз + ручной EAN `3017620422003`

## Архитектура

MVVM + Combine + UIKit Storyboards. Гамбургер-меню. Префикс `NMR*`, папки по фичам. Persistence: Core Data (`NMRMealStore`). SPM: OrderedCollections. Без Alamofire.

## Уникальные фичи

XP, бейджи, стрики. Слоты STAGE 1 / STAGE 2 / BOSS / BONUS (BONUS только в EATEN). Стрик-календарь плана (~28 дней).

## Чем отличается

Аркадный неон и геймификация на Storyboards + Core Data. Не стеклянный поднос, не дубовая кладовая, не служебная записка, не акварельная кухня, не брутальный сигнал.

## Сборка

```bash
cd NeonMorsel
xcodegen generate
xcodebuild -scheme NeonMorsel -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO
```

## Поток

Onboard → Today → Search/Scan → Detail (граммы) → Assign (EATEN или PLAN) → Today.
Меню: Eaten, Plan, Wish, Scan, Settings / Goals.
Порция: `kcal = kcal100 * grams / 100` (то же для P/C/F). kJ: `/ 4.184`.
EAN: 8–14 цифр; UPC-12 → `0` + код. Каталог: `world.openfoodfacts.org`.

## Промпты ассетов

Все картинки — pixel art, 16-bit, retro game, neon. Комментарии продублированы в `Assets.xcassets/*/Contents.json` → `info.comment`.

| Asset | Prompt |
|---|---|
| AppIcon | Pixel-art 16-bit retro video game app icon, square composition. A neon arcade cabinet shaped like a bite of food, glowing magenta and cyan outlines on deep purple-black background. Tiny pixel burger and ramen sprites on the cabinet screen, chunky pixels, CRT scanlines, no text, no letters, no watermark. |
| NMRSplash | Pixel-art 16-bit retro game splash illustration, tall portrait. Dark alley neon food arcade at night, pink and cyan signs, pixel rain, a glowing morsel token on the cobblestones, CRT scanlines, chunky pixels, deep black-purple sky, no text, no letters, no watermark. |
| NMROnboardInsert | Pixel-art 16-bit retro game onboarding scene: a player character inserting a glowing neon coin into an arcade cabinet labeled only with food icons, magenta cyan lime glow, dark background, chunky pixels, no readable text, no watermark. |
| NMROnboardScan | Pixel-art 16-bit retro game onboarding scene: handheld barcode scanner shooting a cyan laser at a neon snack carton, power-up sparkles, dark purple room, chunky pixels, no readable text, no watermark. |
| NMROnboardStages | Pixel-art 16-bit retro game onboarding scene: four vertical arcade stages stacked like a boss-rush tower, each platform holding a different pixel meal, neon magenta cyan lime, dark background, chunky pixels, no readable text, no watermark. |
| NMROnboardXP | Pixel-art 16-bit retro game onboarding scene: floating XP stars, pixel badges, and a flame streak icon around a neon trophy plate of food, dark arcade backdrop, chunky pixels, no readable text, no watermark. |
| NMREmptyToday | Pixel-art 16-bit retro empty-state illustration: empty neon plate on a dark arcade table, cyan outline glow, tiny question-mark sparkle, chunky pixels, no readable text, no watermark. |
| NMREmptyEaten | Pixel-art 16-bit retro empty-state: empty pixel lunchbox with magenta zipper glow, dark background, CRT scanlines, chunky pixels, no readable text, no watermark. |
| NMREmptyWish | Pixel-art 16-bit retro empty-state: empty glowing wish chest with a single dim star, cyan and pink neon, dark purple void, chunky pixels, no readable text, no watermark. |
| NMRSlotStage1 | Pixel-art 16-bit retro game icon for breakfast stage: glowing pixel toast and egg on a neon magenta platform labeled only with a sunrise shape, dark background, chunky pixels, no readable letters, no watermark. |
| NMRSlotStage2 | Pixel-art 16-bit retro game icon for midday stage: pixel bento box on a cyan neon catwalk, sparks, dark background, chunky pixels, no readable letters, no watermark. |
| NMRSlotBoss | Pixel-art 16-bit retro game icon for boss meal: giant pixel steak and lava rice bowl on a throne of neon purple pixels, menacing glow, dark background, chunky pixels, no readable letters, no watermark. |
| NMRSlotBonus | Pixel-art 16-bit retro game icon for bonus snack: pixel candy bar and soda can exploding with lime sparkles, arcade bonus feel, dark background, chunky pixels, no readable letters, no watermark. |
| NMRFoodRamen | Pixel-art 16-bit retro food sprite: steaming neon ramen bowl with cyan noodles and magenta broth glow, isolated on dark purple, chunky pixels, no text, no watermark. |
| NMRFoodBurger | Pixel-art 16-bit retro food sprite: chunky pixel burger with glowing cheese drip, neon pickles, isolated on dark purple, no text, no watermark. |
| NMRFoodSushi | Pixel-art 16-bit retro food sprite: glow sushi roll with cyan rice and magenta fish, isolated on dark purple, chunky pixels, no text, no watermark. |
| NMRFoodCola | Pixel-art 16-bit retro food sprite: arcade soda can dripping neon lime sparks, isolated on dark purple, chunky pixels, no text, no watermark. |
| NMRFoodApple | Pixel-art 16-bit retro food sprite: cyber apple with magenta outline and cyan leaf, isolated on dark purple, chunky pixels, no text, no watermark. |
| NMRFoodTaco | Pixel-art 16-bit retro food sprite: volt taco with lime lightning lettuce, isolated on dark purple, chunky pixels, no text, no watermark. |
| NMRFoodYogurt | Pixel-art 16-bit retro food sprite: plasma yogurt cup with swirling pink cyan cream, isolated on dark purple, chunky pixels, no text, no watermark. |
| NMRFoodBanana | Pixel-art 16-bit retro food sprite: bit banana with pixel bruises glowing yellow-cyan, isolated on dark purple, chunky pixels, no text, no watermark. |
| NMRTexGrid | Seamless pixel-art 16-bit retro texture: dark purple grid floor with faint cyan neon tiles and CRT scanline overlay, repeating game dungeon floor, no text, no watermark. |
| NMRTexScanline | Seamless pixel-art 16-bit retro texture: horizontal CRT scanlines over deep black-violet, sparse magenta dust pixels, arcade monitor overlay, no text, no watermark. |
| NMRUIButton | Pixel-art 16-bit retro UI chrome: a glowing neon arcade button, rounded rectangle, magenta outline cyan inner glow, empty center, dark background, chunky pixels, no text, no watermark. |
| NMRUIFrame | Pixel-art 16-bit retro UI chrome: ornate neon picture frame, double magenta-cyan pixel border with corner bolts, empty dark center, chunky pixels, no text, no watermark. |
| NMRUIPanel | Pixel-art 16-bit retro UI chrome: HUD panel plaque, dark slab with cyan bezel and magenta corner ticks, empty center for numbers, chunky pixels, no text, no watermark. |
