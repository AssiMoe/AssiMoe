AssiCustoms.HTML = [==[<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8">
<style>
]==] .. AssiCustoms.FontCSS .. [==[
html { font-size: 10px; }
* { margin: 0; padding: 0; box-sizing: border-box; -webkit-box-sizing: border-box; }
html, body { height: 100%; overflow: hidden; }
body { background: #181818; color: #969696; font-family: Barlow, "Segoe UI", Roboto, Arial, sans-serif; font-size: 1.6rem; font-weight: 400; line-height: 1.4; -webkit-font-smoothing: antialiased; -webkit-user-select: none; user-select: none; cursor: default; }
h1, h2, h3, b, .strong { color: #fff; font-weight: 500; }
h1 { font-size: 5.6rem; line-height: 1.1; letter-spacing: -.1rem; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
h2 { font-size: 2.6rem; line-height: 1.2; }
h3 { font-size: 2.2rem; line-height: 1.3; }
.label { font-size: 1.3rem; font-weight: 500; letter-spacing: .11rem; text-transform: uppercase; }
button { background: transparent; border: 0; border-radius: 0; outline: none; color: inherit; font-family: inherit; font-size: 1.6rem; font-weight: 500; line-height: 1.2; cursor: pointer; white-space: nowrap; -webkit-transition: background-color .15s, color .15s, border-color .15s; transition: background-color .15s, color .15s, border-color .15s; }
.keys button:focus, .keys input:focus { outline: 2px solid #f6e500; outline-offset: 2px; }
.btn { height: 4.8rem; padding: 0 2.2rem; border: 1px solid #fff; color: #fff; font-size: 1.4rem; letter-spacing: .14rem; text-transform: uppercase; }
.btn:hover { background: #fff; color: #181818; }
.btn.small { height: 4rem; padding: 0 1.6rem; font-size: 1.3rem; }
.btn.main { background: #da291c; border-color: #da291c; color: #fff; }
.btn.main:hover { background: #b01e0a; border-color: #b01e0a; }
.btn.wide { width: 100%; height: 6rem; font-size: 1.6rem; }
.btn[disabled], .btn[disabled]:hover { background: #303030; border-color: #303030; color: #8f8f8f; cursor: default; }
.link { font-size: 1.5rem; font-weight: 400; text-decoration: underline; }
.link:hover { color: #fff; }
.cross { width: 4.8rem; height: 4.8rem; color: #969696; font-size: 3.2rem; font-weight: 400; line-height: 1; }
.cross:hover { color: #fff; }
input[type=text] { width: 100%; height: 4.8rem; padding: 0 1.4rem; background: #181818; border: 1px solid #666; border-radius: .4rem; outline: none; color: #fff; font-family: inherit; font-size: 1.7rem; -webkit-user-select: text; user-select: text; }
input[type=text]:focus { border-color: #fff; }
input[type=range] { -webkit-appearance: none; display: block; width: 100%; height: .8rem; background-color: #4a4a4a; border-radius: .4rem; outline: none; cursor: pointer; }
input[type=range]::-webkit-slider-thumb { -webkit-appearance: none; width: 2.2rem; height: 2.2rem; background: #fff; border: .3rem solid #181818; border-radius: 50%; }
::-webkit-scrollbar { width: .8rem; }
::-webkit-scrollbar-track { background: transparent; }
::-webkit-scrollbar-thumb { background: #4a4a4a; }
.scroll { position: absolute; left: 0; right: 0; overflow-x: hidden; overflow-y: auto; }
.nav { position: absolute; left: 0; right: 0; top: 0; height: 7.2rem; border-bottom: 1px solid #303030; white-space: nowrap; }
.nav .cross { position: absolute; right: 1.6rem; top: .9rem; }
.tab { position: relative; height: 7.2rem; vertical-align: middle; margin-right: 2.8rem; border-bottom: .3rem solid transparent; font-size: 1.4rem; letter-spacing: .065rem; text-transform: uppercase; }
.tab:hover { color: #fff; }
.tab.on { color: #fff; border-bottom-color: #fff; }
.tab i { position: absolute; right: -1rem; top: 2.4rem; width: .6rem; height: .6rem; background: #fff; border-radius: 50%; }
.block { padding: 2.6rem 3.2rem 2.8rem; border-bottom: 1px solid #303030; }
.head { display: table; width: 100%; }
.head > div { display: table-cell; vertical-align: middle; }
.head .now { width: 1%; color: #fff; font-size: 2.2rem; font-weight: 500; text-align: right; white-space: nowrap; }
.sub .link { margin-left: 1.4rem; }
.gap { height: 2.2rem; }
.dot { display: inline-block; width: 1.6rem; height: 1.6rem; margin-right: .8rem; border: 1px solid rgba(128, 128, 128, .6); border-radius: 50%; vertical-align: -.2rem; }
.swatches { margin: 2.2rem -2rem 1rem 0; font-size: 0; }
.swatch { width: 4.2rem; height: 4.2rem; margin: 0 1.8rem 1.8rem 0; background-image: -webkit-linear-gradient(top, rgba(255, 255, 255, .16), rgba(255, 255, 255, 0) 50%, rgba(0, 0, 0, .16)); border: 1px solid rgba(128, 128, 128, .55); border-radius: 50%; }
.swatch.off { background-image: -webkit-linear-gradient(45deg, rgba(150, 150, 150, 0) 47%, #969696 47%, #969696 53%, rgba(150, 150, 150, 0) 53%); }
.swatch.on { box-shadow: 0 0 0 .3rem #181818, 0 0 0 .5rem #fff; }
.mix { display: table; width: 100%; }
.mix > div { display: table-row; }
.mix > div > div { display: table-cell; height: 3.4rem; vertical-align: middle; }
.mix .name { width: 11rem; font-size: 1.5rem; }
input.hue { background-image: -webkit-linear-gradient(left, #f00, #ff0, #0f0, #0ff, #00f, #f0f, #f00); }
.seg { margin: 2rem -.4rem 0 0; overflow: hidden; }
.seg > * { display: block; float: left; padding: .8rem .4rem .8rem 0; font-size: 1.5rem; text-align: left; }
.seg i { display: block; height: .5rem; margin-bottom: 1rem; background: #4a4a4a; }
.seg .on i { background: #fff; }
.seg button:hover, .seg .cur { color: #fff; }
.seg button:hover i { background: #969696; }
.seg .on:hover i { background: #fff; }
.step { width: 4.4rem; height: 4.4rem; background: #303030; color: #fff; font-size: 2.4rem; font-weight: 400; }
.step:hover { background: #4a4a4a; }
.step + span { display: inline-block; min-width: 8.6rem; font-size: 1.8rem; text-align: center; }
.lines { display: table; width: 100%; }
.line { display: table-row; }
.line > div { display: table-cell; padding: 1.6rem 0 1.6rem 1.6rem; border-top: 1px solid #303030; vertical-align: middle; }
.line > div:first-child { padding-left: 0; }
.line b { display: block; font-size: 1.8rem; }
.fit { width: 1%; text-align: right; white-space: nowrap; }
.price { min-width: 10rem; color: #fff; font-weight: 500; }
.actions { margin-top: 2.4rem; }
.actions button { margin-right: 1.6rem; }
.pair button + button { margin-left: .8rem; }
.empty { padding: 1.6rem 0; }
.field { float: left; width: 33.33%; margin-bottom: 2rem; padding-right: 1.6rem; }
.field label { display: block; margin-bottom: .6rem; overflow: hidden; font-size: 1.5rem; text-overflow: ellipsis; white-space: nowrap; }
.two .field { width: 50%; }
.clear { clear: both; }
.tile { height: 4.4rem; margin: 0 .8rem .8rem 0; padding: 0 1.6rem; border: 1px solid #d2d2d2; color: #181818; font-size: 1.5rem; }
.tile:hover { border-color: #181818; }
.tile.on { background: #181818; border-color: #181818; color: #fff; }
.sheet { background: #fff; color: #666; }
.sheet h1, .sheet h2, .sheet h3, .sheet b, .sheet .now, .sheet .price, .sheet .total { color: #181818; }
.sheet .btn { border-color: #181818; color: #181818; }
.sheet .btn:hover, .sheet .btn.fill { background: #181818; color: #fff; }
.sheet .btn.fill:hover { background: #4a4a4a; border-color: #4a4a4a; }
.sheet .btn.main { background: #da291c; border-color: #da291c; color: #fff; }
.sheet .btn.main:hover { background: #b01e0a; border-color: #b01e0a; }
.sheet .btn[disabled], .sheet .btn[disabled]:hover { background: #ebebeb; border-color: #ebebeb; color: #767676; }
.sheet .link:hover { color: #181818; }
.sheet .line > div, .sheet .block { border-color: #d2d2d2; }
.sheet .block { padding: .4rem 0 2.6rem; border-bottom: 0; }
.sheet .seg i { background: #d2d2d2; }
.sheet .seg .on i { background: #181818; }
.sheet .seg button:hover, .sheet .seg .cur { color: #181818; }
.sheet .step { background: #ebebeb; color: #181818; }
.sheet .step:hover { background: #d2d2d2; }
.sheet .swatch.on { box-shadow: 0 0 0 .3rem #fff, 0 0 0 .5rem #181818; }
.sheet input[type=text] { background: #fff; border-color: #8f8f8f; color: #181818; }
.sheet input[type=text]:focus { border-color: #181818; }
.sheet ::-webkit-scrollbar-thumb, .sheet::-webkit-scrollbar-thumb { background: #d2d2d2; }
.sheet .hint { margin-bottom: 2.4rem; padding: 1.4rem 1.6rem; background: #ebebeb; color: #181818; }
.total { color: #fff; font-size: 3.6rem; font-weight: 500; line-height: 1.2; letter-spacing: -.04rem; }
#catalog, #menu { position: absolute; left: 0; top: 0; right: 0; bottom: 0; display: none; }
#catalog { -webkit-animation: enter .3s ease-out; }
#catalog .nav { padding-left: 3.2rem; }
#opts { top: 7.2rem; bottom: 16.8rem; }
.foot { position: absolute; left: 0; right: 0; bottom: 0; height: 16.8rem; padding: 1.8rem 3.2rem 0; border-top: 1px solid #303030; background: #181818; }
.foot .head { height: 5rem; margin-bottom: 1.8rem; }
.foot .total { text-align: right; }
#menu .nav { padding-left: 4rem; }
#menu .nav b { display: inline-block; margin-right: 4.8rem; font-size: 2.2rem; line-height: 6.9rem; vertical-align: middle; }
#left { top: 7.2rem; bottom: 0; right: 62%; padding: 3.6rem 4rem; }
#right { top: 7.2rem; bottom: 0; left: 38%; padding: 3.6rem 4rem; }
#left h2 { margin-bottom: 1.6rem; }
#menu.single #left { right: 0; padding-top: 18%; text-align: center; }
#menu.single #right { display: none; }
@-webkit-keyframes enter { from { opacity: 0; -webkit-transform: translateX(4rem); } to { opacity: 1; -webkit-transform: none; } }
</style>
</head>
<body>
<div id="catalog">
<div class="nav"><span id="ctabs"></span><button class="cross" data-a="close" id="x1">&times;</button></div>
<div class="scroll" id="opts"></div>
<div class="foot"><div class="head"><div id="count"></div><div class="total" id="total"></div></div><button class="btn main wide" data-a="order" id="buy"></button></div>
</div>
<div id="menu">
<div class="nav"><b>AssiCustoms</b><span id="mtabs"></span><button class="cross" data-a="close" id="x2">&times;</button></div>
<div class="scroll" id="left"></div>
<div class="scroll sheet" id="right"></div>
</div>
<script>
(function () {
'use strict';
var L = {}, P = {}, M = { sign: '$', left: true, sep: ',' };
var started = false, mode = '', cat = null, catTab = '', picks = {};
var S = {}, tab = '', extra = { key: null, value: null }, jobs = {}, drawn = {}, slid = '';
var CATS = ['paint', 'body', 'neon', 'perf'];
var COLORS = [0xFFFFFF, 0xC0C5CA, 0x6B7078, 0x101010, 0xE22718, 0x7A0F12, 0xF26A1B, 0xF4B400, 0x7AC142, 0x0B5D2E, 0x14A3A3, 0x1C69D4, 0x12275C, 0x6A2FB5, 0xE0559B, 0x5B3A1E];

function el(id) { return document.getElementById(id); }
function t(key) { return L[key] || key; }
function list(value) { return value && value.length ? value : []; }
function own(obj, key) { return Object.prototype.hasOwnProperty.call(obj, key); }
function esc(value) {
    return String(value).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;').replace(/'/g, '&#39;');
}
function money(value) {
    if (value <= 0) { return t('ui_free'); }
    var text = String(Math.round(value)).replace(/\B(?=(\d{3})+(?!\d))/g, function () { return M.sep; });
    return M.left ? M.sign + text : text + M.sign;
}
function send(action, data) {
    if (window.assi && window.assi.send) { window.assi.send(action, JSON.stringify(data || {})); }
}
function hex(value) {
    var text = Math.max(0, value).toString(16);
    while (text.length < 6) { text = '0' + text; }
    return '#' + text;
}
function toHsv(value) {
    var r = (value >> 16 & 255) / 255, g = (value >> 8 & 255) / 255, b = (value & 255) / 255;
    var max = Math.max(r, g, b), d = max - Math.min(r, g, b), h = 0;
    if (d > 0) {
        if (max === r) { h = ((g - b) / d + 6) % 6; } else if (max === g) { h = (b - r) / d + 2; } else { h = (r - g) / d + 4; }
    }
    return [Math.round(h * 60), Math.round(max === 0 ? 0 : d / max * 100), Math.round(max * 100)];
}
function fromHsv(h, s, v) {
    s /= 100; v /= 100;
    function part(n) {
        var k = (n + h / 60) % 6;
        return Math.round((v - v * s * Math.max(0, Math.min(k, 4 - k, 1))) * 255);
    }
    return part(5) * 65536 + part(3) * 256 + part(1);
}
function label(entry) {
    if (!entry.name) { return t('opt_' + entry.key); }
    var text = String(entry.name).replace(/_/g, ' ');
    return text.charAt(0).toUpperCase() + text.slice(1);
}
function gain(key, value) {
    return key !== 'turbo' && P[key] && value > 0 ? '+' + Math.round((P[key][value - 1] - 1) * 100) + ' %' : '';
}
function valueText(key, value) {
    if (key === 'color' || key === 'neon') { return value < 0 ? t('ui_off') : hex(value).toUpperCase(); }
    if (key === 'turbo') { return value ? t('ui_with') : t('ui_without'); }
    if (P[key]) { return value ? t('ui_stage') + ' ' + value + ', ' + gain(key, value) : t('ui_stock'); }
    return String(value + 1);
}
function valueHtml(key, value) {
    var dot = (key === 'color' || key === 'neon') && value >= 0 ? '<span class="dot" style="background:' + hex(value) + '"></span>' : '';
    return dot + esc(valueText(key, value));
}
function priceOf(option, value) {
    if (value < 0) { return 0; }
    return option.mul ? option.price * value : option.price;
}
function find(options, key) {
    var i;
    for (i = 0; i < options.length; i++) { if (options[i].key === key) { return options[i]; } }
    return null;
}
function button(text, action, data, cls, disabled) {
    var html = '<button class="' + (cls || '') + '" data-a="' + action + '"', key;
    for (key in data) { if (own(data, key)) { html += ' data-' + key + '="' + esc(data[key]) + '"'; } }
    return html + (disabled ? ' disabled' : '') + '>' + text + '</button>';
}
function priceTag(option) {
    var single = option.mul && option.n > 2;
    return money(option.price) + (single && option.price > 0 ? ' ' + t('ui_per_stage') : '');
}
function shade(from, to) { return '-webkit-linear-gradient(left, ' + hex(from) + ', ' + hex(to) + ')'; }
function shades(hsv) { return ['', shade(fromHsv(hsv[0], 0, hsv[2]), fromHsv(hsv[0], 100, hsv[2])), shade(0, fromHsv(hsv[0], hsv[1], 100))]; }
function slider(name, option, scope, value, max, back) {
    return '<div><div class="name">' + esc(t('ui_' + name)) + '</div><div><input type="range" class="' + name + '" min="0" max="' + max + '" value="' + value + '" data-h="' + name + '" data-k="' + esc(option.key) + '" data-s="' + scope + '"' + (back ? ' style="background-image:' + back + '"' : '') + '></div></div>';
}
function swatch(option, scope, value, color) {
    return '<button class="swatch' + (color < 0 ? ' off' : '') + (color === value ? ' on' : '') + '" title="' + (color < 0 ? esc(t('ui_off')) : hex(color)) + '"' + (color < 0 ? '' : ' style="background-color:' + hex(color) + '"') + ' data-a="pick" data-s="' + scope + '" data-k="' + esc(option.key) + '" data-v="' + color + '"></button>';
}
function colorControl(option, scope, value) {
    var html = '<div class="swatches">' + (option.off ? swatch(option, scope, value, -1) : ''), hsv = toHsv(value < 0 ? 0x1C69D4 : value), backs = shades(hsv), i;
    for (i = 0; i < COLORS.length - (option.off ? 1 : 0); i++) { html += swatch(option, scope, value, COLORS[i]); }
    return html + '</div><div class="mix">' + slider('hue', option, scope, hsv[0], 359, '') + slider('sat', option, scope, hsv[1], 100, backs[1]) + slider('val', option, scope, hsv[2], 100, backs[2]) + '</div>';
}
function stageControl(option, scope, value) {
    var html = '<div class="seg">', i, text;
    for (i = 0; i < option.n; i++) {
        text = P[option.key] && option.key !== 'turbo' && i > 0 ? t('ui_stage') + ' ' + i : valueText(option.key, i);
        html += '<button class="' + (i <= value ? 'on' : '') + (i === value ? ' cur' : '') + '" style="width:' + 100 / option.n + '%" data-a="pick" data-s="' + scope + '" data-k="' + esc(option.key) + '" data-v="' + i + '"><i></i>' + esc(text) + '</button>';
    }
    return html + '</div>';
}
function stepControl(option, scope, value) {
    return button('&lsaquo;', 'pick', { s: scope, k: option.key, v: (value + option.n - 1) % option.n }, 'step') + '<span>' + (value + 1) + ' / ' + option.n + '</span>' + button('&rsaquo;', 'pick', { s: scope, k: option.key, v: (value + 1) % option.n }, 'step');
}
function optionBlock(option, picked, scope) {
    var value = picked === undefined || picked === null ? option.cur : picked, now, body = '';
    if (option.kind === 'color') {
        now = valueHtml(option.key, value);
        body = colorControl(option, scope, value);
    } else if (option.mul) {
        now = esc(gain(option.key, value));
        body = stageControl(option, scope, value);
    } else {
        now = stepControl(option, scope, value);
    }
    return '<div class="block" data-block="1"><div class="head"><div><h3>' + esc(label(option)) + '</h3><div class="sub">' + esc(priceTag(option)) + (value !== option.cur ? button(esc(t('ui_reset')), 'pick', { s: scope, k: option.key, v: option.cur }, 'link') : '') + '</div></div><div class="now" data-value="1">' + now + '</div></div>' + body + '</div>';
}
function keepScroll(node, html) {
    var top = node.scrollTop;
    node.innerHTML = html;
    node.scrollTop = top;
}

function drawFoot() {
    var count = 0, total = 0, key;
    for (key in picks) { if (own(picks, key)) { count++; total += priceOf(find(cat.options, key), picks[key]); } }
    el('count').innerHTML = count ? count + ' ' + esc(t(count === 1 ? 'ui_part' : 'ui_parts')) : esc(t('ui_none'));
    el('total').innerHTML = count ? esc(money(total)) : '';
    el('buy').disabled = count === 0;
    return total;
}
function drawCatalog(reset) {
    var html = '', used = {}, edited = {}, i;
    for (i = 0; i < cat.options.length; i++) {
        used[cat.options[i].cat] = true;
        if (own(picks, cat.options[i].key)) { edited[cat.options[i].cat] = true; }
    }
    for (i = 0; i < CATS.length; i++) {
        if (used[CATS[i]]) {
            if (!catTab) { catTab = CATS[i]; }
            html += button(esc(t('cat_' + CATS[i])) + (edited[CATS[i]] ? '<i></i>' : ''), 'ctab', { t: CATS[i] }, 'tab' + (CATS[i] === catTab ? ' on' : ''));
        }
    }
    el('ctabs').innerHTML = html;
    html = '';
    for (i = 0; i < cat.options.length; i++) {
        if (cat.options[i].cat === catTab) { html += optionBlock(cat.options[i], picks[cat.options[i].key], 'c'); }
    }
    keepScroll(el('opts'), html);
    if (reset) { el('opts').scrollTop = 0; }
    drawFoot();
}
function openCatalog(data) {
    cat = data;
    cat.options = list(cat.options);
    el('catalog').style.display = 'block';
    el('buy').innerHTML = esc(t('ui_order'));
    drawCatalog(true);
}

function itemRow(order, item, side) {
    var right = '', status = 'ui_waiting';
    if (item.state === 'done') { status = 'ui_done'; } else if (item.state === 'ask') { status = 'ui_asking'; } else if (order.busy === item.key) { status = 'ui_installing'; }
    if (side === 'customer' && item.state === 'ask') {
        status = 'ui_new_part';
        right = button(esc(t('ui_accept')), 'answer', { id: order.id, k: item.key, v: 1 }, 'btn small fill') + button(esc(t('ui_decline')), 'answer', { id: order.id, k: item.key, v: 0 }, 'btn small');
    } else if (side === 'tuner' && item.state === 'paid') {
        right = button(esc(t('ui_install')), 'install', { id: order.id, k: item.key }, 'btn small', !!order.busy);
    }
    return '<div class="line"><div><b>' + esc(label(item)) + '</b>' + valueHtml(item.key, item.value) + '</div><div class="fit">' + esc(t(status)) + '</div><div class="fit"><div class="price">' + esc(money(item.price)) + '</div></div><div class="fit pair">' + right + '</div></div>';
}
function itemLines(order, side) {
    var items = list(order.items), html = '<div class="lines">', total = 0, i;
    for (i = 0; i < items.length; i++) {
        html += itemRow(order, items[i], side);
        if (items[i].state !== 'ask') { total += items[i].price; }
    }
    return html + '</div><div class="lines"><div class="line"><div>' + esc(t('ui_total')) + '</div><div class="fit"><div class="total">' + esc(money(total)) + '</div></div></div></div>';
}
function doneCount(order) {
    var items = list(order.items), done = 0, i;
    for (i = 0; i < items.length; i++) { if (items[i].state === 'done') { done++; } }
    return done;
}
function gauge(order) {
    var count = list(order.items).length, done = doneCount(order), html = '<div class="seg">', i;
    for (i = 0; i < count; i++) { html += '<div class="' + (i < done ? 'on' : '') + '" style="width:' + 100 / count + '%"><i></i></div>'; }
    return html + '</div><div>' + done + ' / ' + count + ' ' + esc(t('ui_done')) + '</div><div class="gap"></div>';
}
function orderHead(order, title, who) {
    return '<div class="label">' + esc(title) + '</div><h1>' + esc(order.name) + '</h1><div>#' + order.id + ', ' + esc(who) + '</div>' + gauge(order);
}
function currentOrder(order) {
    var count = list(order.items).length, extras = list(order.extras), ready = count > 0 && doneCount(order) === count, i;
    var html = orderHead(order, t('ui_current'), order.who) + itemLines(order, 'tuner');
    html += '<div class="actions">' + button(esc(t('ui_finish')), 'finish', { id: order.id }, 'btn main', !ready) + button(esc(t('ui_cancel')), 'cancel', { id: order.id }, 'link') + '</div>';
    if (extras.length) {
        html += '<div class="gap"></div><div class="gap"></div><h2>' + esc(t('ui_extra')) + '</h2><div class="gap"></div><div class="lines">';
        for (i = 0; i < extras.length; i++) {
            if (extra.key === extras[i].key) {
                html += '</div><div class="lines"><div class="line"><div></div></div></div>' + optionBlock(extras[i], extra.value, 'x') + '<div class="actions" style="margin:0 0 2.6rem">' + button(esc(t('ui_propose')), 'propose', { id: order.id }, 'btn fill', extra.value === null) + button(esc(t('ui_close')), 'extra', { k: extras[i].key }, 'link') + '</div><div class="lines">';
            } else {
                html += '<div class="line"><div><b>' + esc(label(extras[i])) + '</b></div><div class="fit">' + esc(priceTag(extras[i])) + '</div><div class="fit">' + button('+', 'extra', { k: extras[i].key }, 'step') + '</div></div>';
            }
        }
        html += '</div>';
    }
    return html;
}
function drawWorkshop() {
    var customers = list(S.customers), orders = list(S.orders), html = '<h2>' + esc(S.zone || t('ui_vehicles')) + '</h2>', mine = null, open = '', count, i;
    if (!S.zone) { html += '<div class="empty">' + esc(t('ui_no_zone')) + '</div>'; } else if (!customers.length) { html += '<div class="empty">' + esc(t('ui_no_vehicles')) + '</div>'; }
    html += '<div class="lines">';
    for (i = 0; i < customers.length; i++) {
        html += '<div class="line"><div><b>' + esc(customers[i].name) + '</b>' + esc(customers[i].who) + '</div><div class="fit">' + (customers[i].busy ? esc(t('ui_has_order')) : button(esc(t('ui_open_catalog')), 'offer', { e: customers[i].ent }, 'btn small')) + '</div></div>';
    }
    for (i = 0; i < orders.length; i++) { if (orders[i].mine) { mine = orders[i]; } }
    for (i = 0; i < orders.length; i++) {
        if (!orders[i].mine) {
            count = list(orders[i].items).length;
            open += '<div class="line"><div><b>' + esc(orders[i].name) + '</b>#' + orders[i].id + ', ' + esc(orders[i].who) + ', ' + count + ' ' + esc(t(count === 1 ? 'ui_part' : 'ui_parts')) + '</div><div class="fit">' + (mine ? '' : button(esc(t('ui_accept')), 'accept', { id: orders[i].id }, 'btn small')) + '</div></div>';
        }
    }
    html += '</div><div class="gap"></div><div class="gap"></div><h2>' + esc(t('ui_orders')) + '</h2>' + (open ? '<div class="lines">' + open + '</div>' : '<div class="empty">' + esc(t('ui_no_orders')) + '</div>');
    keepScroll(el('left'), html);
    keepScroll(el('right'), mine ? currentOrder(mine) : '<h2>' + esc(t('ui_no_current')) + '</h2><div class="empty">' + esc(t('ui_take_order')) + '</div>');
}
function drawOwn() {
    if (!S.own) {
        el('left').innerHTML = '<h2>' + esc(t('ui_my_order')) + '</h2><div>' + esc(t('ui_no_own')) + '</div>';
        return;
    }
    keepScroll(el('left'), orderHead(S.own, t('ui_my_order'), S.own.tuner || t('ui_no_tuner')) + button(esc(t('ui_cancel')), 'cancel', { id: S.own.id }, 'link'));
    keepScroll(el('right'), itemLines(S.own, 'customer'));
}
function field(name, text, value) {
    return '<div class="field"><label>' + esc(text) + '</label><input type="text" id="f_' + name + '" value="' + esc(value) + '"></div>';
}
function drawJobs() {
    var teams = list(S.cfg.teams), html = '', i;
    for (i = 0; i < teams.length; i++) { html += button(esc(teams[i]), 'job', { i: i }, 'tile' + (jobs[teams[i]] ? ' on' : '')); }
    el('jobs').innerHTML = html;
}
function drawConfig() {
    var html = '<h2>' + esc(t('ui_prices')) + '</h2><div class="gap"></div>', keys = ['color', 'skin', 'body', 'neon', 'engine', 'brakes', 'turbo', 'tank', 'armor'], chosen = list(S.cfg.jobs), i;
    if (S.jobless) { html = '<div class="hint">' + esc(t('ui_jobless')) + '</div>' + html; }
    for (i = 0; i < keys.length; i++) { html += field(keys[i], t('opt_' + keys[i]), S.cfg.prices[keys[i]]); }
    html += field('commission', t('ui_commission'), S.cfg.commission) + field('seconds', t('ui_seconds'), S.cfg.seconds);
    html += '<div class="clear"></div><div class="gap"></div><h2>' + esc(t('ui_jobs')) + '</h2><div class="gap"></div><div id="jobs"></div><div class="actions">' + button(esc(t('ui_save')), 'save', {}, 'btn main') + '</div>';
    jobs = {};
    for (i = 0; i < chosen.length; i++) { jobs[chosen[i]] = true; }
    keepScroll(el('right'), html);
    drawJobs();
}
function drawZones() {
    var zones = list(S.zones), html = '<h2>' + esc(t('ui_zones')) + '</h2>', i;
    if (!zones.length) { html += '<div class="empty">' + esc(t('ui_no_zones')) + '</div>'; }
    html += '<div class="lines">';
    for (i = 0; i < zones.length; i++) {
        html += '<div class="line"><div><b>' + esc(zones[i].name) + '</b>' + esc(t('ui_radius')) + ' ' + zones[i].r + '</div><div class="fit">' + button(esc(t('ui_delete')), 'zonedel', { i: i + 1 }, 'link') + '</div></div>';
    }
    html += '</div><div class="gap"></div><div class="two">' + field('zname', t('ui_zone_name'), '') + field('zradius', t('ui_radius'), 500) + '</div><div class="clear"></div>' + button(esc(t('ui_zone_add')), 'zoneadd', {}, 'btn');
    keepScroll(el('left'), html);
}
function changed(part, data) {
    var json = JSON.stringify(data === undefined ? null : data);
    if (drawn[part] === json) { return false; }
    drawn[part] = json;
    return true;
}
function drawMenu() {
    var tabs = [], html = '', i;
    if (S.tuner) { tabs.push('workshop'); }
    if (S.own || !S.tuner) { tabs.push('my_order'); }
    if (S.admin) { tabs.push('admin'); }
    if (tabs.indexOf(tab) < 0) { tab = tabs[0]; }
    for (i = 0; i < tabs.length; i++) { html += button(esc(t('ui_' + tabs[i])), 'mtab', { t: tabs[i] }, 'tab' + (tabs[i] === tab ? ' on' : '')); }
    if (changed('tabs', html)) { el('mtabs').innerHTML = html; }
    if (changed('tab', tab)) {
        drawn = { tabs: html, tab: drawn.tab };
        el('left').scrollTop = 0;
        el('right').scrollTop = 0;
    }
    el('menu').className = tab === 'my_order' && !S.own ? 'single' : '';
    if (tab === 'workshop') {
        if (changed('work', [S.zone, S.customers, S.orders])) { drawWorkshop(); }
    } else if (tab === 'my_order') {
        if (changed('own', S.own)) { drawOwn(); }
    } else {
        if (changed('cfg', [S.cfg, S.jobless])) { drawConfig(); }
        if (changed('zones', S.zones)) { drawZones(); }
    }
}
function setState(data) {
    var items, i;
    S = data;
    if (data.tab === 'order') { tab = 'my_order'; }
    if (data.tab === 'auto') {
        tab = data.tuner ? 'workshop' : data.own ? 'my_order' : data.admin ? 'admin' : 'my_order';
        items = data.own ? list(data.own.items) : [];
        for (i = 0; i < items.length; i++) { if (items[i].state === 'ask') { tab = 'my_order'; } }
        if (data.jobless && data.admin) { tab = 'admin'; }
    }
    el('menu').style.display = 'block';
    drawMenu();
}

function myExtra(key) {
    var orders = list(S.orders), i;
    for (i = 0; i < orders.length; i++) { if (orders[i].mine) { return find(list(orders[i].extras), key); } }
    return null;
}
function pick(scope, key, value, light) {
    var option = scope === 'c' ? find(cat.options, key) : myExtra(key);
    if (!option) { return; }
    if (scope === 'c') {
        if (value === option.cur) { delete picks[key]; } else { picks[key] = value; }
        send('preview', { key: key, value: value });
        if (light) { drawFoot(); } else { drawCatalog(false); }
    } else {
        extra.value = value === option.cur ? null : value;
        if (!light) { drawWorkshop(); }
    }
}
function number(id) {
    var text = el(id).value.replace(/\s/g, '');
    return /^\d+$/.test(text) ? parseInt(text, 10) : -1;
}

var actions = {
    close: function () { send('close'); },
    ctab: function (d) { catTab = d('t'); drawCatalog(true); },
    mtab: function (d) { tab = d('t'); drawMenu(); },
    pick: function (d) { pick(d('s'), d('k'), parseInt(d('v'), 10), false); },
    order: function () {
        var items = [], key;
        for (key in picks) { if (own(picks, key)) { items.push({ k: key, v: picks[key] }); } }
        send('order', { items: items, total: drawFoot() });
        el('buy').disabled = true;
        setTimeout(drawFoot, 1500);
    },
    offer: function (d) { send('offer', { ent: parseInt(d('e'), 10) }); },
    accept: function (d) { extra = { key: null, value: null }; send('accept', { id: parseInt(d('id'), 10) }); },
    install: function (d) { send('install', { id: parseInt(d('id'), 10), key: d('k') }); },
    finish: function (d) { send('finish', { id: parseInt(d('id'), 10) }); },
    cancel: function (d) { send('cancel', { id: parseInt(d('id'), 10) }); },
    answer: function (d) { send('answer', { id: parseInt(d('id'), 10), key: d('k'), yes: d('v') === '1' }); },
    extra: function (d) {
        extra = { key: extra.key === d('k') ? null : d('k'), value: null };
        drawWorkshop();
    },
    propose: function (d) {
        send('propose', { id: parseInt(d('id'), 10), key: extra.key, value: extra.value });
        extra = { key: null, value: null };
        drawWorkshop();
    },
    job: function (d) {
        var name = S.cfg.teams[parseInt(d('i'), 10)];
        jobs[name] = !jobs[name];
        drawJobs();
    },
    save: function () {
        var keys = ['color', 'skin', 'body', 'neon', 'engine', 'brakes', 'turbo', 'tank', 'armor'], prices = {}, chosen = [], i, name;
        for (i = 0; i < keys.length; i++) { prices[keys[i]] = number('f_' + keys[i]); }
        for (name in jobs) { if (own(jobs, name) && jobs[name]) { chosen.push(name); } }
        send('config', { prices: prices, commission: number('f_commission'), seconds: number('f_seconds'), jobs: chosen });
    },
    zoneadd: function () { send('zoneadd', { name: el('f_zname').value, radius: number('f_zradius') }); },
    zonedel: function (d) { send('zonedel', { index: parseInt(d('i'), 10) }); }
};

document.addEventListener('click', function (event) {
    var node = event.target;
    while (node && node !== document) {
        if (node.getAttribute && node.getAttribute('data-a')) {
            if (!node.disabled) { actions[node.getAttribute('data-a')](function (name) { return node.getAttribute('data-' + name); }); }
            return;
        }
        node = node.parentNode;
    }
}, false);

function slide(event) {
    var node = event.target, scope, key, block, inputs, value, hsv, backs, proposal;
    if (!node.getAttribute || !node.getAttribute('data-h')) { return; }
    scope = node.getAttribute('data-s');
    key = node.getAttribute('data-k');
    block = node.parentNode;
    while (!block.getAttribute('data-block')) { block = block.parentNode; }
    inputs = block.getElementsByTagName('input');
    if (node === inputs[0] && +inputs[1].value === 0) { inputs[1].value = 100; }
    if (node !== inputs[2] && +inputs[2].value === 0) { inputs[2].value = 100; }
    hsv = [+inputs[0].value, +inputs[1].value, +inputs[2].value];
    backs = shades(hsv);
    inputs[1].style.backgroundImage = backs[1];
    inputs[2].style.backgroundImage = backs[2];
    value = fromHsv(hsv[0], hsv[1], hsv[2]);
    pick(scope, key, value, true);
    block.querySelector('[data-value]').innerHTML = valueHtml(key, value);
    proposal = document.querySelector('[data-a=propose]');
    if (proposal) { proposal.disabled = extra.value === null; }
    slid = scope;
}
document.addEventListener('input', slide, false);
document.addEventListener('change', slide, false);
document.addEventListener('mouseup', function () {
    if (slid === 'c') { drawCatalog(false); } else if (slid === 'x') { drawWorkshop(); }
    slid = '';
}, false);
document.addEventListener('keydown', function (event) { if (event.keyCode === 9) { document.body.className = 'keys'; } }, false);
document.addEventListener('mousedown', function () { document.body.className = ''; }, false);
document.addEventListener('contextmenu', function (event) { event.preventDefault(); }, false);

window.AC = {
    init: function (data) {
        if (started) { return; }
        started = true;
        L = data.lang;
        P = data.perf || {};
        M = data.money;
        mode = data.mode;
        document.documentElement.style.fontSize = (10 * data.scale) + 'px';
        el('x1').title = el('x2').title = t('ui_close');
        if (mode === 'catalog') { openCatalog(data.data); } else { setState(data.data); }
    },
    state: function (data) { if (mode === 'menu') { setState(data); } }
};

var knock = setInterval(function () {
    if (started) { clearInterval(knock); } else { send('ready'); }
}, 100);
}());
</script>
</body>
</html>
]==]
