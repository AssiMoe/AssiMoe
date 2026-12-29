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
    <symbol id="i-bag" viewBox="0 0 64 64">
        <g fill="#FFF4D6" stroke="#E0A030" stroke-width="1.5">
            <circle cx="31" cy="11" r="8"/><circle cx="19" cy="15" r="8"/><circle cx="44" cy="15" r="8"/>
            <circle cx="13" cy="24" r="7"/><circle cx="51" cy="24" r="7"/><circle cx="26" cy="22" r="8"/><circle cx="39" cy="23" r="8"/>
        </g>
        <path fill="#FFFFFF" d="M10 28h44l-6 34H16z"/>
        <path fill="#FF9900" d="M10 28h8.8l3.6 34H16zM27.6 28h8.8l-1.2 34h-6.4zM45.2 28H54l-6 34h-6.4z"/>
        <path fill="#000000" fill-opacity=".18" d="M10 28h44l-.7 4H10.7z"/>
    </symbol>
    <symbol id="i-pop" viewBox="0 0 64 64">
        <path fill="#FFF4D6" stroke="#E0A030" stroke-width="2.5" stroke-linejoin="round" d="M19 20c-1-9 8-15 16-11 5-6 17-3 17 6 9 1 12 12 5 18 5 8-1 17-10 16-2 8-14 10-19 4-8 5-19-1-17-10-8-3-9-14-2-18-1-4 4-7 10-5z"/>
        <path fill="none" stroke="#EBC67A" stroke-width="2.5" stroke-linecap="round" d="M20 21c1 5 5 7 9 6M52 16c-1 6-6 8-10 7M56 33c-6 0-9 4-9 8M28 52c0-6 3-9 7-9M12 43c4-5 9-5 12-2"/>
    </symbol>
    <symbol id="i-kernel" viewBox="0 0 64 64">
        <path fill="#FF9900" d="M32 60C18 52 9 38 11 21 13 8 23 4 32 4s19 4 21 17c2 17-7 31-21 39z"/>
        <path fill="#FFC23D" d="M32 52C22 45 16 35 17 22 18 13 25 10 32 10s14 3 15 12c1 13-5 23-15 30z"/>
        <path fill="#FFF4D6" d="M32 60c-6-3.5-10.5-8.3-14-14 8-5 20-5 28 0-3.5 5.7-8 10.5-14 14z"/>
        <ellipse cx="25" cy="19" rx="4" ry="6" fill="#FFFFFF" fill-opacity=".7"/>
    </symbol>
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
        <button class="logo" id="home" data-tip="home"><svg aria-hidden="true"><use href="#i-bag"/></svg>Corn<b>Hub</b></button>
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
        <div class="empty" id="empty"><svg aria-hidden="true"><use href="#i-bag"/></svg><p id="empty-text"></p></div>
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
            <label><span data-text="f_cat"></span><select id="f-cat"></select></label>
            <label><span data-text="f_dur"></span><input id="f-dur" type="text" maxlength="8" placeholder="3:25" required></label>
            <button class="btn on" id="f-save"></button>
            <button class="btn" id="f-cancel" type="button" data-text="cancel"></button>
        </form>
        <div id="rows"></div>
    </section>
</main>

<footer data-text="footer"></footer>

<dialog id="settings">
    <h2 data-text="settings"></h2>
    <label><span data-text="language"></span><select id="language"></select></label>
    <label class="check"><input id="intro-on" type="checkbox"><span data-text="intro"></span></label>
    <button class="btn on" id="settings-close" data-text="close"></button>
</dialog>

<div id="toast" role="status"></div>

<div id="intro" hidden>
    <div id="flash"></div>
    <svg id="kernel" aria-hidden="true"><use href="#i-kernel"/></svg>
    <div id="slam"><div class="logo"><svg aria-hidden="true"><use href="#i-bag"/></svg>Corn<b>Hub</b></div></div>
    <button id="skip" data-text="skip"></button>
</div>

<script>
]==] .. CornHub.JS .. [==[
</script>
</body>
</html>
]==]
