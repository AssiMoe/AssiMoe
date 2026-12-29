AssiCustoms.HTML = [==[<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8">
<style>
html { font-size: 10px; }
* { margin: 0; padding: 0; box-sizing: border-box; -webkit-box-sizing: border-box; }
html, body { height: 100%; overflow: hidden; }
body { background: #000; color: #bbb; font-family: "Segoe UI", Roboto, Arial, sans-serif; font-size: 1.5rem; font-weight: 300; line-height: 1.45; -webkit-user-select: none; user-select: none; cursor: default; }
h1, h2, h3, b, button, .label { font-weight: 700; }
h1 { color: #fff; font-size: 3.2rem; line-height: 1.15; text-transform: uppercase; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
h2 { color: #fff; font-size: 2rem; line-height: 1.2; text-transform: uppercase; margin-bottom: 1.6rem; }
h3 { color: #fff; font-size: 1.6rem; }
.label { font-size: 1.2rem; letter-spacing: .15rem; text-transform: uppercase; }
button { font-family: inherit; font-size: 1.3rem; letter-spacing: .15rem; text-transform: uppercase; color: #fff; background: transparent; border: 1px solid #7e7e7e; border-radius: 0; height: 4rem; padding: 0 1.8rem; cursor: pointer; white-space: nowrap; }
button:hover { border-color: #fff; background: #262626; }
button:active { background: #3c3c3c; }
button:focus { outline: 2px solid #1c69d4; outline-offset: 1px; }
button.fill { background: #fff; color: #000; border-color: #fff; }
button.fill:hover { background: #ddd; }
button.stop { border-color: #e22718; }
button.stop:hover { background: #e22718; border-color: #e22718; }
button[disabled], button[disabled]:hover { color: #7e7e7e; background: #1a1a1a; border-color: #3c3c3c; cursor: default; }
button.wide { width: 100%; height: 5rem; font-size: 1.5rem; }
input[type=text] { width: 100%; height: 4rem; padding: 0 1.2rem; background: #1a1a1a; border: 1px solid #7e7e7e; border-radius: 0; color: #fff; font-family: inherit; font-size: 1.5rem; -webkit-user-select: text; user-select: text; }
input[type=text]:focus { outline: none; border-color: #fff; }
input[type=range] { -webkit-appearance: none; display: block; width: 100%; height: 1.2rem; margin: .4rem 0 1.4rem; background: #3c3c3c; border-radius: 0; cursor: pointer; }
input[type=range]::-webkit-slider-thumb { -webkit-appearance: none; width: 1.2rem; height: 2.4rem; background: #fff; border: 2px solid #000; border-radius: 0; }
input.hue { background-image: -webkit-linear-gradient(left, #f00, #ff0, #0f0, #0ff, #00f, #f0f, #f00); background-image: linear-gradient(to right, #f00, #ff0, #0f0, #0ff, #00f, #f0f, #f00); }
::-webkit-scrollbar { width: 1rem; }
::-webkit-scrollbar-track { background: #0d0d0d; }
::-webkit-scrollbar-thumb { background: #3c3c3c; }
.bar { position: absolute; left: 0; right: 0; height: .4rem; background: #1c69d4; }
.bar i { position: absolute; right: 0; top: 0; bottom: 0; width: 18%; background: #fff; }
.scroll { position: absolute; left: 0; right: 0; overflow-x: hidden; overflow-y: auto; }
.close { position: absolute; right: 2.4rem; top: 2.4rem; }
.tabs { white-space: nowrap; }
.tab { height: 4.8rem; padding: 0; margin-right: 2.6rem; border: 0; border-bottom: .3rem solid transparent; color: #bbb; }
.tab:hover { background: transparent; color: #fff; }
.tab.on { color: #fff; border-bottom-color: #1c69d4; }
.block { padding: 2.2rem 2.4rem; border-bottom: 1px solid #3c3c3c; }
.block .head { display: table; width: 100%; margin-bottom: 1.4rem; }
.block .head div { display: table-cell; vertical-align: baseline; }
.right { text-align: right; }
.price { color: #e6e6e6; white-space: nowrap; }
.tile { vertical-align: top; min-width: 5.2rem; height: 4.4rem; padding: 0 1.4rem; margin: 0 .6rem .6rem 0; background: #1a1a1a; border-color: #3c3c3c; }
.tile.on { background: #fff; color: #000; border-color: #fff; }
.swatch { vertical-align: top; width: 4.4rem; min-width: 0; height: 4.4rem; padding: 0; margin: 0 .6rem .6rem 0; border: 1px solid #7e7e7e; }
.swatch.on { border: .3rem solid #fff; outline: 1px solid #1c69d4; }
.dot { display: inline-block; width: 1.6rem; height: 1.6rem; margin-right: .7rem; border: 1px solid #7e7e7e; vertical-align: -.2rem; }
.row { display: table; width: 100%; background: #0d0d0d; border: 1px solid #262626; margin-bottom: .6rem; }
.row > div { display: table-cell; vertical-align: middle; padding: 1.2rem 1.4rem; }
.row .right { white-space: nowrap; width: 1%; }
.row b { display: block; color: #fff; }
.card { background: #1a1a1a; padding: 2rem; margin-bottom: 1.6rem; }
.card .row { background: #0d0d0d; }
.actions { margin-top: 1.4rem; }
.actions button { margin-right: .8rem; }
.empty { padding: 1.6rem 0; }
.hint { background: #1a1a1a; border-left: .4rem solid #e22718; color: #fff; padding: 1.2rem 1.6rem; margin-bottom: 1.6rem; }
.field { margin-bottom: 1.4rem; }
.field label { display: block; margin-bottom: .5rem; }
.half { float: left; width: 50%; padding-right: 1.4rem; }
.clear { clear: both; }
#catalog, #menu { position: absolute; left: 0; top: 0; right: 0; bottom: 0; display: none; }
#catalog .top { position: absolute; left: 0; right: 0; top: 0; height: 12.6rem; padding: 2.4rem; }
#catalog h1 { margin-top: .8rem; }
#catalog .bar { top: 12.6rem; }
#catalog .tabs { position: absolute; left: 0; right: 0; top: 13rem; height: 5rem; padding: 0 2.4rem; border-bottom: 1px solid #3c3c3c; }
#catalog .scroll { top: 18rem; bottom: 17rem; }
#catalog .foot { position: absolute; left: 0; right: 0; bottom: 0; height: 17rem; padding: 1.8rem 2.4rem; border-top: 1px solid #3c3c3c; background: #0d0d0d; }
#catalog .sum { display: table; width: 100%; margin-bottom: 1.2rem; }
#catalog .sum div { display: table-cell; vertical-align: baseline; }
#catalog .sum .total { color: #fff; font-size: 2.4rem; font-weight: 700; text-align: right; }
#catalog .drag { font-size: 1.3rem; margin-top: .9rem; }
#menu { border: 1px solid #3c3c3c; }
#menu .top { position: absolute; left: 0; right: 0; top: 0; height: 8.8rem; padding: 2.4rem 2.8rem; }
#menu .bar { top: 8.8rem; }
#menu .tabs { position: absolute; left: 0; right: 0; top: 9.2rem; height: 5rem; padding: 0 2.8rem; border-bottom: 1px solid #3c3c3c; }
#left { top: 14.2rem; bottom: 0; right: 62%; padding: 2.8rem; border-right: 1px solid #3c3c3c; }
#right { top: 14.2rem; bottom: 0; left: 38%; padding: 2.8rem; }
#menu.single #left { right: 0; border-right: 0; }
#menu.single #right { display: none; }
</style>
</head>
<body>
<div id="catalog">
<div class="top"><div class="label" id="by"></div><h1 id="car"></h1><button class="close" data-a="close" id="x1">X</button></div>
<div class="bar"><i></i></div>
<div class="tabs" id="ctabs"></div>
<div class="scroll" id="opts"></div>
<div class="foot"><div class="sum"><div id="count"></div><div class="total" id="total"></div></div><button class="fill wide" data-a="order" id="buy"></button><div class="drag" id="drag"></div></div>
</div>
<div id="menu">
<div class="top"><h1>AssiCustoms</h1><button class="close" data-a="close" id="x2">X</button></div>
<div class="bar"><i></i></div>
<div class="tabs" id="mtabs"></div>
<div class="scroll" id="left"></div>
<div class="scroll" id="right"></div>
</div>
<script>
(function () {
'use strict';
var L = {}, M = { sign: '$', left: true, sep: ',' };
var started = false, mode = '', cat = null, catTab = '', picks = {};
var S = {}, tab = '', extra = { key: null, value: null }, jobs = {}, drawn = {}, slid = '';
var CATS = ['paint', 'skin', 'body', 'neon', 'perf'];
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
function valueText(key, value) {
    if (key === 'color' || key === 'neon') { return value < 0 ? t('ui_off') : hex(value).toUpperCase(); }
    if (key === 'turbo') { return value ? t('ui_with') : t('ui_without'); }
    if (key === 'engine' || key === 'brakes' || key === 'tank' || key === 'armor') { return value ? t('ui_stage') + ' ' + value : t('ui_stock'); }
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
function slider(name, option, scope, value, max, cls) {
    return '<label class="label">' + esc(t('ui_' + name)) + '</label><input type="range" class="' + cls + '" min="0" max="' + max + '" value="' + value + '" data-h="' + name + '" data-k="' + esc(option.key) + '" data-s="' + scope + '">';
}
function optionBlock(option, picked, scope) {
    var value = picked === undefined || picked === null ? option.cur : picked, i, hsv;
    var html = '<div class="block" data-block="' + esc(scope + option.key) + '"><div class="head"><div><h3>' + esc(label(option)) + '</h3></div><div class="right price">' + esc(priceTag(option)) + '</div></div>';
    if (option.kind === 'color') {
        if (option.off) { html += '<div>' + button(esc(t('ui_off')), 'pick', { s: scope, k: option.key, v: -1 }, 'tile' + (value < 0 ? ' on' : '')) + '</div>'; }
        for (i = 0; i < COLORS.length; i++) {
            html += '<button class="swatch' + (COLORS[i] === value ? ' on' : '') + '" title="' + hex(COLORS[i]) + '" style="background:' + hex(COLORS[i]) + '" data-a="pick" data-s="' + scope + '" data-k="' + esc(option.key) + '" data-v="' + COLORS[i] + '"></button>';
        }
        hsv = toHsv(value < 0 ? 0x1C69D4 : value);
        html += '<div style="padding-top:1rem">' + slider('hue', option, scope, hsv[0], 359, 'hue') + slider('sat', option, scope, hsv[1], 100, '') + slider('val', option, scope, hsv[2], 100, '') + '</div>';
        html += '<div data-value="1">' + valueHtml(option.key, value) + '</div>';
    } else {
        for (i = 0; i < option.n; i++) {
            html += button(esc(valueText(option.key, i)), 'pick', { s: scope, k: option.key, v: i }, 'tile' + (i === value ? ' on' : ''));
        }
    }
    if (scope === 'c' && own(picks, option.key)) { html += '<div class="actions">' + button(esc(t('ui_reset')), 'pick', { s: scope, k: option.key, v: option.cur }) + '</div>'; }
    return html + '</div>';
}
function keepScroll(node, html) {
    var top = node.scrollTop;
    node.innerHTML = html;
    node.scrollTop = top;
}

function drawFoot() {
    var count = 0, total = 0, key;
    for (key in picks) { if (own(picks, key)) { count++; total += priceOf(find(cat.options, key), picks[key]); } }
    el('count').innerHTML = count + ' ' + esc(t(count === 1 ? 'ui_part' : 'ui_parts'));
    el('total').innerHTML = esc(money(total));
    el('buy').disabled = count === 0;
    return total;
}
function drawCatalog(reset) {
    var html = '', used = {}, i;
    for (i = 0; i < cat.options.length; i++) { used[cat.options[i].cat] = true; }
    for (i = 0; i < CATS.length; i++) {
        if (used[CATS[i]]) {
            if (!catTab) { catTab = CATS[i]; }
            html += button(esc(t('cat_' + CATS[i])), 'ctab', { t: CATS[i] }, 'tab' + (CATS[i] === catTab ? ' on' : ''));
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
    el('by').innerHTML = esc(t('ui_catalog') + ' ' + t('ui_by') + ' ' + data.tuner);
    el('car').innerHTML = esc(data.name);
    el('buy').innerHTML = esc(t('ui_order'));
    el('drag').innerHTML = esc(t('ui_drag'));
    drawCatalog(true);
}

function itemRow(order, item, side) {
    var right = '', status = 'ui_waiting';
    if (item.state === 'done') { status = 'ui_done'; } else if (item.state === 'ask') { status = 'ui_asking'; } else if (order.busy === item.key) { status = 'ui_installing'; }
    if (side === 'customer' && item.state === 'ask') {
        status = 'ui_new_part';
        right = button(esc(t('ui_accept')), 'answer', { id: order.id, k: item.key, v: 1 }, 'fill') + ' ' + button(esc(t('ui_decline')), 'answer', { id: order.id, k: item.key, v: 0 });
    } else if (side === 'tuner' && item.state === 'paid') {
        right = button(esc(t('ui_install')), 'install', { id: order.id, k: item.key }, 'fill', !!order.busy);
    }
    return '<div class="row"><div><b>' + esc(label(item)) + '</b>' + valueHtml(item.key, item.value) + '</div><div class="right">' + esc(t(status)) + '</div><div class="right price">' + esc(money(item.price)) + '</div>' + (right ? '<div class="right">' + right + '</div>' : '') + '</div>';
}
function orderHead(order, who) {
    return '<h3>#' + order.id + ' ' + esc(order.name) + '</h3><div style="margin-bottom:1.4rem">' + esc(who) + '</div>';
}
function orderTotal(order) {
    var items = list(order.items), total = 0, i;
    for (i = 0; i < items.length; i++) { if (items[i].state !== 'ask') { total += items[i].price; } }
    return '<div class="right"><span class="label">' + esc(t('ui_total')) + '</span> <b class="price">' + esc(money(total)) + '</b></div>';
}
function currentOrder(order) {
    var items = list(order.items), extras = list(order.extras), ready = items.length > 0, i, html;
    html = '<h2>' + esc(t('ui_current')) + '</h2><div class="card">' + orderHead(order, order.who);
    for (i = 0; i < items.length; i++) {
        html += itemRow(order, items[i], 'tuner');
        if (items[i].state !== 'done') { ready = false; }
    }
    html += orderTotal(order) + '<div class="actions">' + button(esc(t('ui_finish')), 'finish', { id: order.id }, 'fill', !ready) + button(esc(t('ui_cancel')), 'cancel', { id: order.id }, 'stop') + '</div></div>';
    if (extras.length) {
        html += '<h2>' + esc(t('ui_extra')) + '</h2>';
        for (i = 0; i < extras.length; i++) {
            html += '<div class="row"><div><b>' + esc(label(extras[i])) + '</b></div><div class="right price">' + esc(priceTag(extras[i])) + '</div><div class="right">' + button(extra.key === extras[i].key ? '&ndash;' : '+', 'extra', { k: extras[i].key }) + '</div></div>';
            if (extra.key === extras[i].key) {
                html += '<div class="card">' + optionBlock(extras[i], extra.value, 'x') + '<div class="actions">' + button(esc(t('ui_propose')), 'propose', { id: order.id }, 'fill', extra.value === null) + '</div></div>';
            }
        }
    }
    return html;
}
function drawWorkshop() {
    var customers = list(S.customers), orders = list(S.orders), html = '<h2>' + esc(t('ui_vehicles')) + '</h2>', i, mine = null, open = '';
    if (S.zone) { html += '<div class="label" style="margin-bottom:1.4rem">' + esc(S.zone) + '</div>'; }
    if (!S.zone) { html += '<div class="empty">' + esc(t('ui_no_zone')) + '</div>'; } else if (!customers.length) { html += '<div class="empty">' + esc(t('ui_no_vehicles')) + '</div>'; }
    for (i = 0; i < customers.length; i++) {
        html += '<div class="card"><h3>' + esc(customers[i].who) + '</h3><div>' + esc(customers[i].name) + '</div><div class="actions">' + button(esc(t(customers[i].busy ? 'ui_has_order' : 'ui_open_catalog')), 'offer', { e: customers[i].ent }, customers[i].busy ? '' : 'fill', customers[i].busy) + '</div></div>';
    }
    keepScroll(el('left'), html);
    for (i = 0; i < orders.length; i++) { if (orders[i].mine) { mine = orders[i]; } }
    for (i = 0; i < orders.length; i++) {
        if (!orders[i].mine) {
            open += '<div class="row"><div><b>#' + orders[i].id + ' ' + esc(orders[i].name) + '</b>' + esc(orders[i].who) + ', ' + list(orders[i].items).length + ' ' + esc(t(list(orders[i].items).length === 1 ? 'ui_part' : 'ui_parts')) + '</div><div class="right">' + button(esc(t('ui_accept')), 'accept', { id: orders[i].id }, 'fill', !!mine) + '</div></div>';
        }
    }
    keepScroll(el('right'), (mine ? currentOrder(mine) + '<div style="height:3rem"></div>' : '') + '<h2>' + esc(t('ui_orders')) + '</h2>' + (open || '<div class="empty">' + esc(t('ui_no_orders')) + '</div>'));
}
function drawOwn() {
    var html = '<h2>' + esc(t('ui_my_order')) + '</h2>', items, i;
    if (!S.own) {
        html += '<div class="empty">' + esc(t('ui_no_own')) + '</div>';
    } else {
        items = list(S.own.items);
        html += '<div class="card">' + orderHead(S.own, S.own.tuner || t('ui_no_tuner'));
        for (i = 0; i < items.length; i++) { html += itemRow(S.own, items[i], 'customer'); }
        html += orderTotal(S.own) + '<div class="actions">' + button(esc(t('ui_cancel')), 'cancel', { id: S.own.id }, 'stop') + '</div></div>';
    }
    keepScroll(el('left'), html);
}
function field(name, text, value) {
    return '<div class="half field"><label class="label">' + esc(text) + '</label><input type="text" id="f_' + name + '" value="' + esc(value) + '"></div>';
}
function drawJobs() {
    var teams = list(S.cfg.teams), html = '', i;
    for (i = 0; i < teams.length; i++) { html += button(esc(teams[i]), 'job', { i: i }, 'tile' + (jobs[teams[i]] ? ' on' : '')); }
    el('jobs').innerHTML = html;
}
function drawConfig() {
    var html = '<h2>' + esc(t('ui_prices')) + '</h2>', keys = ['color', 'skin', 'body', 'neon', 'engine', 'brakes', 'turbo', 'tank', 'armor'], chosen = list(S.cfg.jobs), i;
    if (S.jobless) { html = '<div class="hint">' + esc(t('ui_jobless')) + '</div>' + html; }
    for (i = 0; i < keys.length; i++) { html += field(keys[i], t('opt_' + keys[i]), S.cfg.prices[keys[i]]); }
    html += field('commission', t('ui_commission'), S.cfg.commission) + field('seconds', t('ui_seconds'), S.cfg.seconds);
    html += '<div class="clear"></div><h2>' + esc(t('ui_jobs')) + '</h2><div id="jobs"></div><div class="actions">' + button(esc(t('ui_save')), 'save', {}, 'fill') + '</div>';
    jobs = {};
    for (i = 0; i < chosen.length; i++) { jobs[chosen[i]] = true; }
    keepScroll(el('right'), html);
    drawJobs();
}
function drawZones() {
    var zones = list(S.zones), html = '<h2>' + esc(t('ui_zones')) + '</h2>', i;
    if (!zones.length) { html += '<div class="empty">' + esc(t('ui_no_zones')) + '</div>'; }
    for (i = 0; i < zones.length; i++) {
        html += '<div class="row"><div><b>' + esc(zones[i].name) + '</b>' + esc(t('ui_radius')) + ' ' + zones[i].r + '</div><div class="right">' + button(esc(t('ui_delete')), 'zonedel', { i: i + 1 }, 'stop') + '</div></div>';
    }
    html += '<div style="height:2rem"></div>' + field('zname', t('ui_zone_name'), '') + field('zradius', t('ui_radius'), 500) + '<div class="clear"></div>' + button(esc(t('ui_zone_add')), 'zoneadd', {}, 'fill');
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
    el('menu').className = tab === 'my_order' ? 'single' : '';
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
    var node = event.target, scope, key, block, inputs, value, view, proposal;
    if (!node.getAttribute || !node.getAttribute('data-h')) { return; }
    scope = node.getAttribute('data-s');
    key = node.getAttribute('data-k');
    block = node.parentNode.parentNode;
    inputs = block.getElementsByTagName('input');
    value = fromHsv(+inputs[0].value, +inputs[1].value, +inputs[2].value);
    pick(scope, key, value, true);
    view = block.querySelector('[data-value]');
    view.innerHTML = valueHtml(key, value);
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
document.addEventListener('contextmenu', function (event) { event.preventDefault(); }, false);

window.AC = {
    init: function (data) {
        if (started) { return; }
        started = true;
        L = data.lang;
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
