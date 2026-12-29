CornHub.HTML = [==[
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>CornHub</title>
<style>
]==] .. CornHub.CSS .. [==[
</style>
</head>
<body>
<svg hidden>
    <symbol id="i-pop" viewBox="0 0 64 64"><g fill="#A8620F"><circle cx="20" cy="23" r="16.7"/><circle cx="41" cy="15" r="12.7"/><circle cx="52" cy="32" r="11.2"/><circle cx="41" cy="49" r="13.2"/><circle cx="21" cy="48" r="10.7"/><circle cx="34" cy="33" r="16.7"/></g><g fill="#F6C968"><circle cx="20" cy="23" r="14.5"/><circle cx="41" cy="15" r="10.5"/><circle cx="52" cy="32" r="9"/><circle cx="41" cy="49" r="11"/><circle cx="21" cy="48" r="8.5"/><circle cx="34" cy="33" r="14.5"/></g><g fill="#FFF3D2"><circle cx="18.4" cy="21" r="12.5"/><circle cx="39.4" cy="13" r="8.5"/><circle cx="50.4" cy="30" r="7"/><circle cx="39.4" cy="47" r="9"/><circle cx="19.4" cy="46" r="6.5"/><circle cx="32.4" cy="31" r="12.5"/></g><g fill="none" stroke="#E3AC49" stroke-width="2.4" stroke-linecap="round"><path d="M33 20c-1 5 2 8 6 8M29 38c-5-2-9 0-11 4M51 42c-4-2-8-1-10 2M33 48c-1-3 0-6 3-8"/></g><path fill="#8A4508" d="M42 36c1-4 6-5 8-2 1 2 0 4-2 4-1 3-6 2-6-2z"/><path fill="#fff" d="M11 19c2-5 6-7 11-6-1 3-7 6-11 6zM37 8c2-2 6-2 8 0-2 1-6 2-8 0z"/></symbol>
    <symbol id="i-bag" viewBox="0 -4 64 68"><use href="#i-pop" width="19" height="19" transform="translate(8 6) rotate(-20 9.5 9.5)"/><use href="#i-pop" width="22" height="22" transform="translate(20 -3) rotate(15 11 11)"/><use href="#i-pop" width="20" height="20" transform="translate(35 1) rotate(60 10 10)"/><use href="#i-pop" width="18" height="18" transform="translate(3 17) rotate(40 9 9)"/><use href="#i-pop" width="19" height="19" transform="translate(43 14) rotate(-50 9.5 9.5)"/><use href="#i-pop" width="20" height="20" transform="translate(15 14) rotate(100 10 10)"/><use href="#i-pop" width="21" height="21" transform="translate(29 13) rotate(-10 10.5 10.5)"/><path fill="#FFF8E8" d="M9 31L13.6 27L18.2 31L22.8 27L27.4 31L32 27L36.6 31L41.2 27L45.8 31L50.4 27L55 31L48 63H16z"/><path fill="#FF9900" d="M9 31L13.6 27L18.2 31L22.4 63H16zM27.4 31L32 27L36.6 31L35.2 63H28.8zM45.8 31L50.4 27L55 31L48 63H41.6z"/><path fill="#000" fill-opacity=".16" d="M42 31L55 31L48 63H40z"/></symbol>
    <symbol id="i-kernel" viewBox="0 0 64 64"><path fill="#A8620F" d="M32 62C15 53 7 38 9 21 11 7 22 2 32 2s21 5 23 19c2 17-6 32-23 41z"/><path fill="#FF9900" d="M32 59C17 51 10 37 12 22 14 10 23 5 32 5s18 5 20 17c2 15-5 29-20 37z"/><path fill="#FFC44A" d="M29 44C20 37 16 29 17 21c1-8 8-12 15-12-6 3-9 8-9 15 0 8 2 14 6 20z"/><path fill="#FFF3D2" d="M32 59c-6-3-10-7-14-13 4-4 9-5 14-5s10 1 14 5c-4 6-8 10-14 13z"/><path fill="#fff" d="M22 17c1-4 4-6 7-6-1 3-3 6-6 9-1 0-1-2-1-3z"/></symbol>
    <symbol id="i-logo" viewBox="0 8 372 68"><path fill="#fff" d="M33.8 70.8Q26.1 70.8 20.2 68.6Q14.2 66.3 10.8 61.5Q7.3 56.7 7 49.1Q6.9 45.8 6.9 42.1Q6.9 38.3 7 34.9Q7.3 27.4 10.8 22.6Q14.4 17.8 20.4 15.5Q26.3 13.2 33.8 13.2Q38.9 13.2 43.6 14.4Q48.4 15.5 52.2 18Q56.1 20.5 58.4 24.4Q60.6 28.2 60.7 33.7Q60.7 34.4 60.2 34.9Q59.7 35.4 59 35.4H42.6Q41.4 35.4 40.8 34.9Q40.2 34.4 39.7 33.1Q38.8 30.6 37.3 29.7Q35.8 28.8 33.7 28.8Q31 28.8 29.5 30.2Q27.9 31.6 27.8 35.3Q27.5 41.8 27.8 48.7Q27.9 52.4 29.5 53.8Q31 55.2 33.7 55.2Q35.8 55.2 37.3 54.2Q38.9 53.3 39.7 50.9Q40.1 49.5 40.7 49Q41.4 48.6 42.6 48.6H59Q59.7 48.6 60.2 49.1Q60.7 49.6 60.7 50.3Q60.6 55.8 58.4 59.6Q56.1 63.5 52.2 66Q48.4 68.5 43.6 69.6Q38.9 70.8 33.8 70.8ZM118.5 70Q117.6 70 117 69.4Q116.3 68.7 116.3 67.8V30.6Q116.3 29.7 117 29Q117.6 28.4 118.5 28.4H132.5Q133.4 28.4 134 29Q134.6 29.7 134.6 30.6V33.4Q137.2 31.1 140.4 29.8Q143.5 28.4 147.1 28.4H151Q151.8 28.4 152.5 29Q153.1 29.7 153.1 30.6V43Q153.1 43.9 152.5 44.6Q151.8 45.2 151 45.2H140.6Q138.2 45.2 137 46.4Q135.8 47.6 135.8 50V67.8Q135.8 68.7 135.2 69.4Q134.6 70 133.7 70ZM158.4 70Q157.5 70 156.9 69.4Q156.3 68.7 156.3 67.8V30.6Q156.3 29.7 156.9 29Q157.5 28.4 158.4 28.4H172.4Q173.3 28.4 173.9 29Q174.6 29.7 174.6 30.6V33.2Q176.6 30.9 180.1 29.2Q183.6 27.6 187.9 27.6Q191.9 27.6 195.5 29.5Q199 31.4 201.2 35.4Q203.4 39.4 203.4 45.8V67.8Q203.4 68.7 202.7 69.4Q202.1 70 201.2 70H185.9Q185.1 70 184.4 69.4Q183.8 68.7 183.8 67.8V46.3Q183.8 44.2 182.7 43Q181.7 41.9 179.8 41.9Q177.9 41.9 176.8 43Q175.8 44.2 175.8 46.3V67.8Q175.8 68.7 175.1 69.4Q174.5 70 173.6 70Z"/><path fill="#FF9900" d="M211.6 70Q210.8 70 210.1 69.4Q209.5 68.8 209.5 67.8V16.2Q209.5 15.3 210.1 14.6Q210.8 14 211.6 14H227.3Q228.2 14 228.8 14.6Q229.5 15.3 229.5 16.2V33H242.4V16.2Q242.4 15.3 243.1 14.6Q243.7 14 244.6 14H260.3Q261.2 14 261.8 14.6Q262.4 15.3 262.4 16.2V67.8Q262.4 68.7 261.8 69.4Q261.2 70 260.3 70H244.6Q243.7 70 243.1 69.4Q242.4 68.7 242.4 67.8V50.6H229.5V67.8Q229.5 68.7 228.8 69.4Q228.2 70 227.3 70ZM284.1 70.8Q280.1 70.8 276.5 68.9Q272.9 67 270.7 63Q268.5 59 268.5 52.6V30.6Q268.5 29.7 269.2 29Q269.8 28.4 270.7 28.4H286Q286.9 28.4 287.5 29Q288.1 29.7 288.1 30.6V52.1Q288.1 56.5 292.1 56.5Q294.1 56.5 295.1 55.4Q296.1 54.2 296.1 52.1V30.6Q296.1 29.7 296.8 29Q297.4 28.4 298.3 28.4H313.5Q314.4 28.4 315 29Q315.7 29.7 315.7 30.6V67.8Q315.7 68.7 315 69.4Q314.4 70 313.5 70H299.5Q298.6 70 298 69.4Q297.3 68.7 297.3 67.8V65.2Q295.3 68.2 291.8 69.5Q288.3 70.8 284.1 70.8ZM351.1 70.8Q347 70.8 344.1 69.5Q341.2 68.2 339.3 66V67.8Q339.3 68.7 338.6 69.4Q338 70 337.1 70H323.5Q322.6 70 322 69.4Q321.4 68.7 321.4 67.8V15.4Q321.4 14.5 322 13.8Q322.6 13.2 323.5 13.2H338.3Q339.2 13.2 339.8 13.8Q340.5 14.5 340.5 15.4V31.4Q342.4 29.6 345.1 28.6Q347.8 27.6 351.1 27.6Q354.6 27.6 357.6 28.7Q360.6 29.8 362.9 32.1Q365.2 34.3 366.6 37.8Q367.9 41.3 368.1 46Q368.2 47.8 368.2 49.1Q368.2 50.5 368.1 52.3Q367.8 57.4 366.5 60.9Q365.1 64.4 362.8 66.6Q360.6 68.8 357.6 69.8Q354.6 70.8 351.1 70.8ZM344.5 56.5Q346 56.5 346.8 55.9Q347.6 55.4 348 54.3Q348.3 53.3 348.5 51.8Q348.7 49.2 348.5 46.6Q348.3 45.1 348 44.1Q347.6 43 346.8 42.5Q346 41.9 344.5 41.9Q343.1 41.9 342.3 42.4Q341.4 42.9 341 43.8Q340.6 44.6 340.5 45.9Q340.4 47.7 340.4 48.8Q340.4 50 340.5 51.8Q340.6 53.3 340.9 54.3Q341.3 55.4 342.2 55.9Q343 56.5 344.5 56.5Z"/><use href="#i-pop" x="60.7" y="22" width="51" height="51"/></symbol>
    <symbol id="i-search" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" d="M16 16l5 5M18 10.5a7.5 7.5 0 1 1-15 0 7.5 7.5 0 0 1 15 0z"/></symbol>
    <symbol id="i-gear" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" d="M4 7h9M19 7h1M4 17h1M11 17h9M16 4.5v5M8 14.5v5"/></symbol>
    <symbol id="i-close" viewBox="0 0 24 24"><path stroke="currentColor" stroke-width="3" stroke-linecap="round" d="M5 5l14 14M19 5L5 19"/></symbol>
    <symbol id="i-eye" viewBox="0 0 24 24"><path fill="currentColor" d="M12 5C6 5 2.5 9.5 1 12c1.5 2.5 5 7 11 7s9.5-4.5 11-7c-1.5-2.5-5-7-11-7zm0 11.5a4.5 4.5 0 1 1 0-9 4.5 4.5 0 0 1 0 9zm0-2.5a2 2 0 1 0 0-4 2 2 0 0 0 0 4z"/></symbol>
    <symbol id="i-up" viewBox="0 0 24 24"><path fill="currentColor" d="M2 10h4v11H2zM8 21V10l5-8c1.7 0 2.7 1.2 2.4 2.8L14.6 9H20c1.5 0 2.4 1.3 2 2.7l-2.2 7.6c-.3 1-1.2 1.7-2.3 1.7z"/></symbol>
    <symbol id="i-down" viewBox="0 0 24 24"><path fill="currentColor" d="M22 14h-4V3h4zM16 3v11l-5 8c-1.7 0-2.7-1.2-2.4-2.8l.8-4.2H4c-1.5 0-2.4-1.3-2-2.7l2.2-7.6C4.5 3.7 5.4 3 6.5 3z"/></symbol>
    <symbol id="i-heart" viewBox="0 0 24 24"><path fill="currentColor" d="M12 21C5 15.5 2 12.2 2 8.3 2 5.3 4.3 3 7.2 3 9 3 10.8 3.9 12 5.4 13.2 3.9 15 3 16.8 3 19.7 3 22 5.3 22 8.3c0 3.9-3 7.2-10 12.7z"/></symbol>
</svg>

<header>
    <div class="wrap top">
        <button class="logo" id="home" data-tip="home"><svg aria-hidden="true"><use href="#i-logo"/></svg></button>
        <form class="search" id="search" role="search">
            <input id="query" type="text" maxlength="100" autocomplete="off" data-hint="search">
            <button data-tip="search"><svg aria-hidden="true"><use href="#i-search"/></svg></button>
        </form>
        <div class="tools">
            <button id="settings-open" data-tip="settings"><svg aria-hidden="true"><use href="#i-gear"/></svg></button>
            <button id="close" data-tip="close"><svg aria-hidden="true"><use href="#i-close"/></svg></button>
        </div>
    </div>
    <nav><div class="wrap" id="nav"></div></nav>
</header>

<main class="wrap">
    <section id="page-list">
        <div class="bar">
            <div><h1 id="heading"></h1><p class="joke" id="joke"></p></div>
            <div class="sort" id="sort" role="group"></div>
        </div>
        <div class="grid" id="grid"></div>
        <div class="empty" id="empty"><svg aria-hidden="true"><use id="empty-icon" href="#i-kernel"/></svg><p id="empty-text"></p></div>
    </section>

    <section id="page-watch" class="watch" hidden>
        <div>
            <div class="screen" id="screen"></div>
            <h1 id="watch-title" tabindex="-1"></h1>
            <div class="panel" id="panel"></div>
        </div>
        <aside><h2 data-text="related"></h2><div class="side" id="related"></div></aside>
    </section>

    <section id="page-admin" hidden>
        <div class="bar"><h1 data-text="admin"></h1></div>
        <form class="form" id="form">
            <label><span data-text="f_link"></span><input id="f-link" type="text" maxlength="300" required></label>
            <label><span data-text="f_title"></span><input id="f-title" type="text" maxlength="100" required></label>
            <label><span data-text="f_dur"></span><input id="f-dur" type="text" maxlength="8" placeholder="3:25" required></label>
            <fieldset><legend data-text="f_cat"></legend><div class="chips" id="f-cat"></div></fieldset>
            <div class="submit">
                <button class="btn" id="f-cancel" type="button" data-text="cancel"></button>
                <button class="btn on" id="f-save"></button>
            </div>
        </form>
        <div id="rows"></div>
    </section>
</main>

<footer><div class="wrap" data-text="footer"></div></footer>

<dialog id="settings" aria-labelledby="settings-title">
    <div class="bar">
        <h2 id="settings-title" data-text="settings"></h2>
        <button class="icon" id="settings-close" data-tip="close"><svg aria-hidden="true"><use href="#i-close"/></svg></button>
    </div>
    <label class="switch"><span data-text="intro"></span><input id="intro-on" type="checkbox"></label>
    <h3 id="language-title" data-text="language"></h3>
    <div class="langs" id="language" role="group" aria-labelledby="language-title"></div>
</dialog>

<div id="toast" role="status"></div>

<div id="intro" hidden>
    <svg id="kernel" aria-hidden="true"><use href="#i-kernel"/></svg>
    <div id="slam"><svg aria-hidden="true"><use href="#i-logo"/></svg></div>
    <button id="skip" data-text="skip"></button>
    <div id="flash"></div>
</div>

<script>
]==] .. CornHub.JS .. [==[
</script>
</body>
</html>
]==]
