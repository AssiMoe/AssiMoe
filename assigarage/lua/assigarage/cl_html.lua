AssiGarage.HTML = [==[<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8">
<style>
]==] .. AssiGarage.FontCSS .. [==[
html { font-size: 10px; }
* { margin: 0; padding: 0; box-sizing: border-box; -webkit-box-sizing: border-box; }
html, body { height: 100%; overflow: hidden; }
body { background: #181818; color: #969696; font-family: Barlow, "Segoe UI", Roboto, Arial, sans-serif; font-size: 1.6rem; font-weight: 400; line-height: 1.4; -webkit-font-smoothing: antialiased; -webkit-user-select: none; user-select: none; cursor: default; }
h1, h2, h3, b { color: #fff; font-weight: 500; }
h1 { font-size: 4.8rem; line-height: 1.1; letter-spacing: -.1rem; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
h2 { font-size: 2.6rem; line-height: 1.2; }
h3 { font-size: 2rem; line-height: 1.3; }
.label { font-size: 1.3rem; font-weight: 500; letter-spacing: .11rem; text-transform: uppercase; }
button { background: transparent; border: 0; border-radius: 0; outline: none; color: inherit; font-family: inherit; font-size: 1.6rem; font-weight: 500; line-height: 1.2; cursor: pointer; white-space: nowrap; -webkit-transition: background-color .15s, color .15s, border-color .15s; transition: background-color .15s, color .15s, border-color .15s; }
.keys button:focus, .keys input:focus { outline: 2px solid #f6e500; outline-offset: 2px; }
.btn { height: 4.8rem; margin: 0 1.2rem 1.2rem 0; padding: 0 2rem; border: 1px solid #fff; color: #fff; font-size: 1.4rem; letter-spacing: .12rem; text-transform: uppercase; }
.btn:hover { background: #fff; color: #181818; }
.btn.small { height: 4rem; margin: 0 0 0 .8rem; padding: 0 1.4rem; font-size: 1.3rem; }
.btn.main { background: #da291c; border-color: #da291c; color: #fff; }
.btn.main:hover { background: #b01e0a; border-color: #b01e0a; }
.link { margin: 0 1.6rem 1.2rem 0; font-size: 1.5rem; font-weight: 400; text-decoration: underline; }
.link:hover { color: #fff; }
.cross { width: 4.8rem; height: 4.8rem; color: #969696; font-size: 3.2rem; font-weight: 400; line-height: 1; }
.cross:hover { color: #fff; }
input[type=text] { width: 100%; height: 4.8rem; padding: 0 1.4rem; background: #181818; border: 1px solid #666; border-radius: .4rem; outline: none; color: #fff; font-family: inherit; font-size: 1.7rem; -webkit-user-select: text; user-select: text; }
input[type=text]:focus { border-color: #fff; }
::-webkit-input-placeholder { color: #8f8f8f; }
::-webkit-scrollbar { width: .8rem; }
::-webkit-scrollbar-track { background: transparent; }
::-webkit-scrollbar-thumb { background: #4a4a4a; }
.scroll { position: absolute; left: 0; right: 0; bottom: 0; overflow-x: hidden; overflow-y: auto; }
.nav { position: absolute; left: 0; right: 0; top: 0; height: 7.2rem; padding-left: 3.2rem; border-bottom: 1px solid #303030; white-space: nowrap; }
.nav b { display: inline-block; margin-right: 4.8rem; font-size: 2.2rem; line-height: 6.9rem; vertical-align: middle; }
.nav .cross { position: absolute; right: 1.6rem; top: .9rem; }
#where { position: absolute; right: 8rem; top: 0; line-height: 7.1rem; }
.tab { position: relative; height: 7.2rem; margin-right: 2.8rem; border-bottom: .3rem solid transparent; font-size: 1.4rem; letter-spacing: .065rem; text-transform: uppercase; vertical-align: middle; }
.tab:hover { color: #fff; }
.tab.on { border-bottom-color: #fff; color: #fff; }
#left { position: absolute; left: 0; top: 7.2rem; bottom: 0; width: 40%; }
#head { position: absolute; left: 0; right: 0; top: 0; height: 8rem; padding: 1.6rem 3.2rem; }
#subs { display: none; position: absolute; left: 0; right: 0; top: 0; height: 5.6rem; padding: 0 3.2rem; border-bottom: 1px solid #303030; white-space: nowrap; }
#subs .tab { height: 5.6rem; margin-right: 2rem; font-size: 1.3rem; }
#list { top: 8rem; }
.admin #subs { display: block; }
.admin #head { top: 5.6rem; }
.admin #list { top: 13.6rem; }
.nosearch #head { display: none; }
.nosearch #list { top: 5.6rem; }
#stage { position: absolute; left: 40%; right: 0; top: 7.2rem; bottom: 0; padding: 2.8rem 4rem; background: #303030; }
#right { top: 7.2rem; left: 40%; padding: 3.2rem 4rem 4rem; }
.group { padding: 2.2rem 3.2rem .8rem; }
.row { display: table; width: 100%; min-height: 6.8rem; padding: 0 3.2rem; border-left: .4rem solid transparent; font-size: 1.5rem; font-weight: 400; text-align: left; white-space: normal; }
.row > span { display: table-cell; padding: 1.2rem 0; border-top: 1px solid #303030; vertical-align: middle; }
.row b { display: block; font-size: 1.8rem; word-break: break-word; }
.row .fit { color: #fff; }
.row:hover { background: #222; }
.row.on { background: #303030; border-left-color: #da291c; }
.fit { width: 1%; padding-left: 1.6rem !important; text-align: right; white-space: nowrap; }
.empty { padding: 1.6rem 0; }
#list .empty, #list .pad { padding: 1.6rem 3.2rem; }
#list .pad .empty { padding: .8rem 0; }
.offer { margin: 1.6rem 3.2rem 0; padding: 1.6rem; background: #303030; }
.offer div { margin-bottom: 1.2rem; }
.offer .btn { margin: 0 .8rem 0 0; }
.gap { height: 2.8rem; }
.lines { display: table; width: 100%; margin-top: 1rem; }
.line { display: table-row; }
.line > div { display: table-cell; padding: 1.2rem 0; border-top: 1px solid #d2d2d2; vertical-align: middle; }
.line b { display: block; font-size: 1.7rem; }
.field { float: left; width: 50%; margin-bottom: 1.8rem; padding-right: 1.6rem; }
.field.third { width: 33.33%; }
.field.full { width: 100%; }
.field label { display: block; margin-bottom: .6rem; overflow: hidden; font-size: 1.5rem; text-overflow: ellipsis; white-space: nowrap; }
.clear { clear: both; }
.tiles { margin: 1rem 0 1.4rem; }
.tile { min-height: 4.4rem; max-width: 100%; margin: 0 .8rem .8rem 0; padding: 0 1.6rem; overflow: hidden; border: 1px solid #8f8f8f; color: #181818; font-size: 1.5rem; text-overflow: ellipsis; }
.tile:hover { border-color: #181818; }
.tile.on { background: #181818; border-color: #181818; color: #fff; }
.swatches { margin: 1.4rem 0 .6rem; font-size: 0; }
.swatch { width: 4.4rem; height: 4.4rem; margin: 0 1.4rem 1.4rem 0; border: 1px solid rgba(128, 128, 128, .55); border-radius: 50%; }
.swatch.off { background-image: -webkit-linear-gradient(45deg, rgba(150, 150, 150, 0) 47%, #767676 47%, #767676 53%, rgba(150, 150, 150, 0) 53%); }
.swatch.on { box-shadow: 0 0 0 .3rem #fff, 0 0 0 .5rem #181818; }
.meters { display: table; width: 100%; margin-bottom: 2.4rem; }
.meters > div { display: table-cell; width: 50%; padding-right: 2.4rem; }
.meter { height: .6rem; margin-top: .8rem; background: #d2d2d2; }
.meter i { display: block; height: 100%; background: #181818; }
.meter.low i { background: #da291c; }
.meters span { float: right; color: #181818; font-weight: 500; }
.sheet { background: #fff; color: #666; }
.sheet h1, .sheet h2, .sheet h3, .sheet b, .total { color: #181818; }
.sheet .btn { border-color: #181818; color: #181818; }
.sheet .btn:hover { background: #181818; color: #fff; }
.sheet .btn.main { background: #da291c; border-color: #da291c; color: #fff; }
.sheet .btn.main:hover { background: #b01e0a; border-color: #b01e0a; }
.sheet .btn[disabled], .sheet .btn[disabled]:hover { background: #ebebeb; border-color: #ebebeb; color: #767676; cursor: default; }
.sheet .link:hover { color: #181818; }
.sheet input[type=text] { background: #fff; border-color: #8f8f8f; color: #181818; }
.sheet input[type=text]:focus { border-color: #181818; }
.sheet::-webkit-scrollbar-thumb { background: #d2d2d2; }
.hint { margin-bottom: 2.4rem; padding: 1.4rem 1.6rem; background: #ebebeb; color: #181818; }
.total { margin-bottom: 1.6rem; font-size: 3.6rem; font-weight: 500; line-height: 1.2; letter-spacing: -.04rem; }
</style>
</head>
<body>
<div id="menu">
<div class="nav"><b>AssiGarage</b><span id="tabs"></span><span id="where"></span><button class="cross" data-a="close" id="x">&times;</button></div>
<div id="left"><div id="subs"></div><div id="head"><input type="text" id="q" maxlength="60"></div><div class="scroll" id="list"></div></div>
<div id="stage"></div>
<div class="scroll sheet" id="right"></div>
</div>
<script>
(function () {
'use strict';
var L = {}, M = {}, S = {}, CAT = [], BYKEY = {}, SRC = null;
var started = false, tab = '', sub = 'vehicles', sel = {}, find = {}, dirty = {}, pick = {}, color = -1, armed = '', shown = '', slotsOn = false;
var STAGE = 42, MAXROWS = 200;
var COLORS = [0xFFFFFF, 0xC0C5CA, 0x6B7078, 0x101010, 0xE22718, 0x7A0F12, 0xF26A1B, 0xF4B400, 0x0B5D2E, 0x1C69D4, 0x12275C, 0x6A2FB5, 0x5B3A1E];
var SUBS = ['vehicles', 'sources', 'places', 'people', 'general'];
var NUMBERS = ['owned', 'out', 'sell', 'repair', 'tow', 'radius', 'leave'], SWITCHES = ['transfer', 'state', 'lock'];

function el(id) { return document.getElementById(id); }
function t(key) { return L[key] || key; }
function list(value) { return value && value.length ? value : []; }
function own(obj, key) { return Object.prototype.hasOwnProperty.call(obj, key); }
function esc(value) {
    return String(value).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;').replace(/'/g, '&#39;');
}
function T(key) { return esc(t(key)); }
function money(value) {
    if (M.free || value <= 0) { return t('ui_free'); }
    var text = String(Math.round(value)).replace(/\B(?=(\d{3})+(?!\d))/g, function () { return M.sep; });
    return M.left ? M.sign + text : text + M.sign;
}
function cost(value) { return M.free || value <= 0 ? '' : ' (' + esc(money(value)) + ')'; }
function send(action, data) {
    if (window.assi && window.assi.send) { window.assi.send(action, JSON.stringify(data || {})); }
}
function hex(value) {
    var text = value.toString(16);
    while (text.length < 6) { text = '0' + text; }
    return '#' + text;
}
function has(values, value) { return list(values).indexOf(value) >= 0; }
function by(items, key, value) {
    var i;
    for (i = 0; i < list(items).length; i++) { if (items[i][key] === value) { return items[i]; } }
    return null;
}
function button(text, action, data, cls, disabled) {
    var html = '<button class="' + (cls || '') + '" data-a="' + action + '"', key;
    for (key in data) { if (own(data, key)) { html += ' data-' + key + '="' + esc(data[key]) + '"'; } }
    return html + (disabled ? ' disabled' : '') + '>' + text + '</button>';
}
function danger(key, action, data, cls) {
    var id = action + JSON.stringify(data);
    data.c = id;
    return button(armed === id ? T('ui_sure') : key, action, data, cls);
}
function field(id, label, value, cls) {
    return '<div class="field ' + (cls || '') + '"><label for="f_' + id + '">' + T(label) + '</label><input type="text" id="f_' + id + '" value="' + esc(own(dirty, 'f_' + id) ? dirty['f_' + id] : value) + '"></div>';
}
function tiles(group, items) {
    var html = '<div class="tiles">', i;
    for (i = 0; i < items.length; i++) { html += button(esc(items[i][1]), 'tile', { g: group, v: items[i][0] }, 'tile' + (has(pick[group], items[i][0]) ? ' on' : '')); }
    return html + '</div>';
}
function row(id, name, info, right, on) {
    return '<button class="row' + (on ? ' on' : '') + '" data-a="select" data-id="' + esc(id) + '"><span><b>' + esc(name) + '</b>' + esc(info) + '</span><span class="fit">' + esc(right) + '</span></button>';
}
function lines(items) { return items.length ? '<div class="lines">' + items.join('') + '</div>' : ''; }
function line(name, info, right) { return '<div class="line"><div><b>' + esc(name) + '</b>' + esc(info) + '</div><div class="fit">' + right + '</div></div>'; }
function value(id) { return el('f_' + id) ? el('f_' + id).value : ''; }
function number(id) {
    var text = value(id).replace(/\s/g, '');
    if (/^\d{1,3}([.,]\d{3})+$/.test(text)) { text = text.replace(/[.,]/g, ''); }
    return /^\d+$/.test(text) ? parseInt(text, 10) : -1;
}
function paint(node, html) {
    if (node.last === html) { return; }
    var top = node.scrollTop, active = document.activeElement, id = active && active.id, at = active && active.selectionStart;
    node.last = html;
    node.innerHTML = html;
    node.scrollTop = top;
    if (id && el(id) && el(id) !== document.activeElement) {
        el(id).focus();
        try { el(id).setSelectionRange(at, at); } catch (error) { return; }
    }
}
function place() { return tab === 'admin' ? sub : tab; }
function match(text) {
    var words = (find[place()] || '').toLowerCase().split(/\s+/), i;
    text = text.toLowerCase();
    for (i = 0; i < words.length; i++) { if (text.indexOf(words[i]) < 0) { return false; } }
    return true;
}
function grouped(items, render) {
    var html = '', group = null, count = 0, i;
    for (i = 0; i < items.length && count < MAXROWS; i++) {
        if (items[i].group !== group) { group = items[i].group; html += '<div class="group label">' + esc(group) + '</div>'; }
        html += render(items[i]);
        count++;
    }
    if (items.length > MAXROWS) { html += '<div class="empty">' + T('ui_more').replace('%d', items.length - MAXROWS) + '</div>'; }
    return html || '<div class="empty">' + T('ui_nothing') + '</div>';
}
function filter(items, extra) {
    var out = [], i;
    for (i = 0; i < items.length; i++) { if ((!extra || extra(items[i])) && match(items[i].name + ' ' + items[i].group + ' ' + (items[i].family || ''))) { out.push(items[i]); } }
    return out;
}
function served(entry) { return !S.place || !list(S.place.cats).length || has(S.place.cats, entry.cat); }
function limits(entry) {
    var parts = [];
    if (list(entry.jobs).length) { parts.push(t('ui_jobs') + ': ' + entry.jobs.join(', ')); }
    if (list(entry.ranks).length) { parts.push(t('ui_ranks') + ': ' + entry.ranks.join(', ')); }
    return parts.join(' | ');
}
function stage(label, name, model, paintColor, skin) {
    var data = { model: model || '', color: paintColor === undefined ? -1 : paintColor, skin: skin === undefined ? 0 : skin }, json = JSON.stringify(data);
    if (name) { paint(el('stage'), '<div class="label">' + esc(label) + '</div><h1>' + esc(name) + '</h1>'); }
    el('stage').style.display = name ? 'block' : 'none';
    el('right').style.top = name ? (7.2 + (window.innerHeight / parseFloat(document.documentElement.style.fontSize) - 7.2) * STAGE / 100) + 'rem' : '7.2rem';
    if (json !== shown) { shown = json; send('preview', data); }
}

function drawDealer() {
    var items = filter(CAT, function (entry) { return !entry.service && served(entry); }), entry = BYKEY[sel.dealer], html, i;
    if (!entry || entry.service || !served(entry)) { entry = items[0]; sel.dealer = entry && entry.key; }
    paint(el('list'), grouped(items, function (item) { return row(item.key, item.name, has(S.denied, item.key) ? t('ui_locked') : '', money(item.price), item.key === sel.dealer); }));
    if (!entry) { stage(); paint(el('right'), '<h2>' + T('ui_no_offer') + '</h2>'); return; }
    stage(entry.group, entry.name, entry.model, color, 0);
    html = '<div class="total">' + esc(money(entry.price)) + '</div>';
    if (limits(entry)) { html += '<div class="hint">' + esc(limits(entry)) + '</div>'; }
    html += '<h3>' + T('ui_color') + '</h3><div class="swatches"><button class="swatch off' + (color < 0 ? ' on' : '') + '" title="' + T('ui_stock') + '" data-a="color" data-v="-1"></button>';
    for (i = 0; i < COLORS.length; i++) { html += '<button class="swatch' + (color === COLORS[i] ? ' on' : '') + '" title="' + hex(COLORS[i]) + '" style="background-color:' + hex(COLORS[i]) + '" data-a="color" data-v="' + COLORS[i] + '"></button>'; }
    html += '</div>' + button(T('ui_buy'), 'buy', { k: entry.key }, 'btn main', has(S.denied, entry.key) || list(S.owned).length >= S.max);
    html += '<div>' + list(S.owned).length + ' / ' + S.max + ' ' + T('ui_places_used') + '</div>';
    paint(el('right'), html);
}

function meter(label, percent) {
    return '<div>' + T(label) + '<span>' + percent + ' %</span><div class="meter' + (percent <= 25 ? ' low' : '') + '"><i style="width:' + percent + '%"></i></div></div>';
}
function meters(item) { return S.state ? '<div class="meters">' + meter('ui_health', item.health) + meter('ui_fuel', item.fuel) + '</div>' : ''; }
function status(item) { return t(item.missing ? 'ui_missing' : item.health === 0 ? 'ui_broken' : item.out ? 'ui_out' : 'ui_in'); }
function liveButtons(id, locked) {
    var html = S.place && S.place.garage ? button(T('ui_store'), 'act', { n: 'store', id: id }, 'btn main') : '';
    return html + button(T(locked ? 'ui_unlock' : 'ui_lock'), 'act', { n: 'lock', id: id }, 'btn') + danger(T('ui_tow') + cost(S.tow), 'act', { n: 'tow', id: id }, 'btn');
}
function people(items, action, id) {
    var html = '<div class="tiles">', i;
    for (i = 0; i < items.length; i++) { html += button(esc(items[i].name), action, { id: id, sid: items[i].sid }, 'tile'); }
    return items.length ? html + '</div>' : '<div class="empty">' + T('ui_nobody') + '</div>';
}
function drawService(entry, item) {
    stage(t('ui_service'), entry.name, entry.model, -1, 0);
    paint(el('right'), item.id ? meters(item) + liveButtons(item.id, item.locked) : S.place && S.place.garage ? button(T('ui_spawn'), 'service', { k: item.key }, 'btn main', !served(entry)) : '<div class="hint">' + T('ui_go_garage') + '</div>');
}
function drawOwned(item) {
    var html = meters(item), here = S.place && S.place.garage, held = [], free = [], near = list(S.near), i;
    stage(item.name ? item.orig : BYKEY[item.key] ? BYKEY[item.key].group : '', item.name || item.orig, item.model, item.color, item.skin);
    if (item.missing) { html += '<div class="hint">' + T('ui_missing_long') + '</div>'; }
    if (!here && !item.out) { html += '<div class="hint">' + T('ui_go_garage') + '</div>'; }
    if (item.out) {
        html += liveButtons(item.id, item.locked);
    } else if (here) {
        html += item.health > 0 ? button(T('ui_spawn'), 'act', { n: 'spawn', id: item.id }, 'btn main', item.missing) : '';
        if (item.health < 100) { html += button(T('ui_repair') + cost(item.repair), 'price', { n: 'repair', id: item.id, p: item.repair }, 'btn' + (item.health > 0 ? '' : ' main')); }
    }
    if (S.place && S.place.dealer && !item.out) { html += danger(T('ui_sell') + cost(item.sell), 'price', { n: 'sell', id: item.id, p: item.sell }, 'btn'); }
    html += button(T(item.fav ? 'ui_unfav' : 'ui_fav'), 'act', { n: 'fav', id: item.id }, 'btn');
    html += '<div class="gap"></div>' + field('name', 'ui_name', item.name) + '<div class="field"><label>&nbsp;</label>' + button(T('ui_save'), 'rename', { id: item.id }, 'btn') + '</div><div class="clear"></div>';
    html += '<h3>' + T('ui_keys') + '</h3>';
    for (i = 0; i < list(item.keys).length; i++) { held.push(line(item.keys[i].name, '', button(T('ui_take_key'), 'keydel', { id: item.id, sid: item.keys[i].sid }, 'btn small'))); }
    for (i = 0; i < near.length; i++) { if (!by(item.keys, 'sid', near[i].sid)) { free.push(near[i]); } }
    html += lines(held) + '<div class="gap" style="height:1.4rem"></div><div>' + T('ui_give_key') + '</div>' + people(free, 'keyadd', item.id);
    if (S.transfer && !item.out) {
        html += '<div class="gap"></div><h3>' + T('ui_transfer') + '</h3><div class="gap" style="height:1.2rem"></div>' + (M.free ? '' : field('price', 'ui_price', 0) + '<div class="clear"></div>') + '<div>' + T('ui_transfer_to') + '</div>' + people(near, 'offer', item.id);
    }
    paint(el('right'), html);
}
function drawGarage() {
    var html = '', offers = list(S.offers), owned = list(S.owned), service = list(S.service), items = [], extra = [], current, i;
    for (i = 0; i < offers.length; i++) {
        html += '<div class="offer"><div><b>' + esc(offers[i].name) + '</b> ' + esc(t('ui_offer').replace('%s', offers[i].who)) + ' ' + esc(money(offers[i].price)) + '</div>' + button(T('ui_accept'), 'answer', { id: offers[i].id, p: offers[i].price, v: 1 }, 'btn small main') + button(T('ui_decline'), 'answer', { id: offers[i].id, p: offers[i].price, v: 0 }, 'btn small') + '</div>';
    }
    for (i = 0; i < owned.length; i++) { if (match(owned[i].name + ' ' + owned[i].orig)) { items.push(owned[i]); } }
    for (i = 0; i < service.length; i++) { if (BYKEY[service[i].key] && match(BYKEY[service[i].key].name)) { extra.push(service[i]); } }
    current = by(owned, 'id', sel.garage) || by(service, 'key', sel.garage);
    if (!current) { current = items[0] || extra[0]; sel.garage = current && (current.orig ? current.id : current.key); }
    html += '<div class="group label">' + T('ui_mine') + ' ' + owned.length + ' / ' + S.max + '</div>';
    for (i = 0; i < items.length; i++) { html += row(items[i].id, (items[i].fav ? '\u2605 ' : '') + (items[i].name || items[i].orig), items[i].name ? items[i].orig : '', status(items[i]), items[i] === current); }
    if (!items.length) { html += '<div class="empty">' + T('ui_no_vehicles') + '</div>'; }
    if (extra.length) { html += '<div class="group label">' + T('ui_service') + '</div>'; }
    for (i = 0; i < extra.length; i++) { html += row(extra[i].key, BYKEY[extra[i].key].name, '', t(extra[i].id ? 'ui_out' : 'ui_in'), extra[i] === current); }
    paint(el('list'), html);
    if (!current) { stage(); paint(el('right'), '<h2>' + T('ui_no_vehicles') + '</h2><div class="empty">' + T('ui_visit_dealer') + '</div>'); return; }
    if (current.orig) { drawOwned(current); } else { drawService(BYKEY[current.key], current); }
}

function drawVehicles() {
    var items = filter(CAT), entry = BYKEY[sel.vehicles] || items[0], teams = [], html, i;
    if (entry && sel.vehicles !== entry.key) { select(entry.key); }
    paint(el('list'), grouped(items, function (item) { return row(item.key, item.name, item.service ? t('ui_service') : limits(item), item.service ? '' : money(item.price), item === entry); }));
    if (!entry) { stage(); paint(el('right'), '<h2>' + T('ui_empty_catalog') + '</h2><div class="empty">' + T('ui_empty_catalog_long') + '</div>'); return; }
    stage(entry.key, entry.name, entry.model, -1, 0);
    for (i = 0; i < list(S.teams).length; i++) { teams.push([S.teams[i], S.teams[i]]); }
    html = field('vname', 'ui_name', entry.name) + field('vcat', 'ui_category', entry.group) + field('vprice', 'ui_price', entry.price) + field('vranks', 'ui_ranks_input', list(entry.ranks).join(', ')) + field('vmodel', 'ui_model', entry.model, 'full');
    html += '<div class="clear"></div><h3>' + T('ui_kind') + '</h3>' + tiles('service', [['0', t('ui_private')], ['1', t('ui_service')]]);
    html += '<h3>' + T('ui_jobs_pick') + '</h3>' + tiles('jobs', teams) + button(T('ui_save'), 'vsave', { k: entry.key }, 'btn main') + danger(T('ui_delete'), 'vdel', { k: entry.key }, 'btn');
    paint(el('right'), html);
}
function sourceRows() { return filter(SRC || [], function (item) { return !BYKEY[item.key]; }); }
function drawSources() {
    var items = sourceRows(), chosen = list(pick.sources), html;
    if (!SRC) { SRC = []; send('sources'); }
    paint(el('list'), grouped(items, function (item) { return row(item.key, item.name, t('fam_' + item.family), has(chosen, item.key) ? '\u2713' : '+', has(chosen, item.key)); }));
    stage();
    html = '<h2>' + T('ui_sources') + '</h2><div class="empty">' + T('ui_sources_long') + '</div>' + (own(dirty, 'f_sprice') ? field('sprice', 'ui_price_new', '') : field('sprice', 'ui_price_new', 10000)) + '<div class="clear"></div>';
    html += button(T('ui_pick_all').replace('%d', Math.min(items.length, MAXROWS)), 'pickall', {}, 'btn', !items.length) + button(T('ui_pick_none'), 'picknone', {}, 'btn', !chosen.length) + '<div class="gap"></div>' + button(T('ui_add').replace('%d', chosen.length), 'vadd', {}, 'btn main', !chosen.length);
    paint(el('right'), html);
}
function categories() {
    var out = [], used = {}, i;
    for (i = 0; i < CAT.length; i++) { if (!own(used, CAT[i].cat)) { used[CAT[i].cat] = true; out.push([CAT[i].cat, CAT[i].group]); } }
    return out;
}
function drawPlaces() {
    var places = list(S.places), item = by(places, 'id', sel.places) || places[0], html = '', slots = [], i;
    if (item && sel.places !== item.id) { select(item.id); }
    for (i = 0; i < places.length; i++) { html += row(places[i].id, places[i].name, t('kind_' + places[i].kind), t('ui_slots') + ': ' + list(places[i].slots).length, places[i] === item); }
    html += '<div class="pad"><div class="gap"></div>' + field('plname', 'ui_place_name', '', 'full') + '<div class="clear"></div>' + button(T('ui_place_add'), 'pladd', {}, 'btn') + '<div>' + T('ui_place_long') + '</div><div class="gap"></div>' + button(T(slotsOn ? 'ui_slots_hide' : 'ui_slots_show'), 'slots', {}, 'btn') + '</div>';
    paint(el('list'), html);
    stage();
    if (!item) { paint(el('right'), '<h2>' + T('ui_no_places') + '</h2><div class="empty">' + T('ui_no_places_long') + '</div>'); return; }
    html = '<h2>' + esc(item.name) + '</h2><div class="gap"></div>';
    if (!list(item.slots).length && item.kind !== 'dealer') { html += '<div class="hint">' + T('ui_no_slots') + '</div>'; }
    html += field('pname', 'ui_name', item.name) + field('pmodel', 'ui_npc_model', item.model) + '<div class="clear"></div><h3>' + T('ui_kind') + '</h3>' + tiles('kind', [['both', t('kind_both')], ['dealer', t('kind_dealer')], ['garage', t('kind_garage')]]);
    html += '<h3>' + T('ui_cats_pick') + '</h3>' + tiles('cats', categories()) + button(T('ui_save'), 'plsave', { id: item.id }, 'btn main') + button(T('ui_npc_move'), 'admin', { n: 'plmove', id: item.id }, 'btn') + danger(T('ui_delete'), 'admin', { n: 'pldel', id: item.id }, 'btn');
    for (i = 0; i < list(item.slots).length; i++) { slots.push(line(t('ui_slot') + ' ' + (i + 1), item.slots[i].x + ', ' + item.slots[i].y + ', ' + item.slots[i].z, button(T('ui_delete'), 'slotdel', { id: item.id, i: i + 1 }, 'btn small'))); }
    html += '<div class="gap"></div><h3>' + T('ui_slots_title') + '</h3>' + lines(slots) + '<div class="gap" style="height:1.4rem"></div>' + button(T('ui_slot_add'), 'admin', { n: 'slotadd', id: item.id }, 'btn') + '<div>' + T('ui_slot_long') + '</div>';
    paint(el('right'), html);
}
function drawPeople() {
    var html = '', q = find.people || '', all = list(S.people), look = S.look, vehicles, cars = [], hits = [], word, i;
    if (/^\d{17}$/.test(q)) { html += row(q, q, 'SteamID64', '', look && look.sid === q); }
    for (i = 0; i < all.length; i++) { if (match(all[i].name + ' ' + all[i].sid)) { html += row(all[i].sid, all[i].name, all[i].sid, '', look && look.sid === all[i].sid); } }
    paint(el('list'), html || '<div class="empty">' + T('ui_nothing') + '</div>');
    stage();
    if (!look) { paint(el('right'), '<h2>' + T('ui_people') + '</h2><div class="empty">' + T('ui_people_long') + '</div>'); return; }
    vehicles = list(look.vehicles);
    for (i = 0; i < vehicles.length; i++) {
        cars.push(line(vehicles[i].name || vehicles[i].orig, '#' + vehicles[i].id + ', ' + status(vehicles[i]) + ', ' + vehicles[i].health + ' %', (vehicles[i].out ? button(T('ui_fetch'), 'admin', { n: 'fetch', id: vehicles[i].id }, 'btn small') : vehicles[i].health < 100 ? button(T('ui_repair'), 'admin', { n: 'fix', id: vehicles[i].id }, 'btn small') : '') + danger(T('ui_delete'), 'admin', { n: 'take', id: vehicles[i].id }, 'btn small')));
    }
    word = (own(dirty, 'f_give') ? dirty.f_give : '').toLowerCase();
    for (i = 0; i < CAT.length && hits.length < 8; i++) { if (!CAT[i].service && (CAT[i].name + ' ' + CAT[i].group).toLowerCase().indexOf(word) >= 0) { hits.push(line(CAT[i].name, CAT[i].group, button(T('ui_give'), 'give', { sid: look.sid, k: CAT[i].key }, 'btn small'))); } }
    paint(el('right'), '<h2>' + esc((by(all, 'sid', look.sid) || { name: look.sid }).name) + '</h2>' + (lines(cars) || '<div class="empty">' + T('ui_no_vehicles') + '</div>') + '<div class="gap"></div><h3>' + T('ui_give_title') + '</h3><div class="gap" style="height:1.2rem"></div>' + field('give', 'ui_search', '', 'full') + '<div class="clear"></div>' + lines(hits));
}
function drawGeneral() {
    var html = '<h2>' + T('ui_general') + '</h2><div class="gap"></div>', items = [], i;
    for (i = 0; i < NUMBERS.length; i++) { html += field(NUMBERS[i], 'cfg_' + NUMBERS[i], S.cfg[NUMBERS[i]], 'third'); }
    for (i = 0; i < SWITCHES.length; i++) { items.push([SWITCHES[i], t('cfg_' + SWITCHES[i])]); }
    html += '<div class="clear"></div><h3>' + T('ui_switches') + '</h3>' + tiles('switches', items) + button(T('ui_save'), 'general', {}, 'btn main');
    stage();
    paint(el('right'), html);
    paint(el('list'), '<div class="pad"><h2>' + T('ui_setup') + '</h2><div class="empty">1. ' + T('ui_setup1') + '</div><div class="empty">2. ' + T('ui_setup2') + '</div><div class="empty">3. ' + T('ui_setup3') + '</div><div class="gap"></div><div>' + CAT.length + ' ' + T('ui_count_vehicles') + '</div><div>' + list(S.places).length + ' ' + T('ui_count_places') + '</div></div>');
}

function select(id) {
    var entry, item;
    if (sel[place()] !== id) { dirty = {}; armed = ''; }
    sel[place()] = id;
    if (tab === 'admin' && sub === 'vehicles') {
        entry = BYKEY[id];
        pick.jobs = entry ? list(entry.jobs).slice() : [];
        pick.service = [entry && entry.service ? '1' : '0'];
    } else if (tab === 'admin' && sub === 'places') {
        item = by(S.places, 'id', id);
        pick.kind = [item ? item.kind : 'both'];
        pick.cats = item ? list(item.cats).slice() : [];
    }
}
function draw() {
    var tabs = [], html = '', i;
    if (S.place && S.place.dealer) { tabs.push('dealer'); }
    tabs.push('garage');
    if (S.admin) { tabs.push('admin'); }
    if (tabs.indexOf(tab) < 0) { tab = tabs[0]; }
    for (i = 0; i < tabs.length; i++) { html += button(T('tab_' + tabs[i]), 'tab', { t: tabs[i] }, 'tab' + (tabs[i] === tab ? ' on' : '')); }
    paint(el('tabs'), html);
    html = '';
    for (i = 0; i < SUBS.length; i++) { html += button(T('sub_' + SUBS[i]), 'sub', { t: SUBS[i] }, 'tab' + (SUBS[i] === sub ? ' on' : '')); }
    paint(el('subs'), html);
    paint(el('where'), S.place ? esc(S.place.name) : '');
    el('menu').className = (tab === 'admin' ? 'admin' : '') + (tab === 'admin' && (sub === 'places' || sub === 'general') ? ' nosearch' : '');
    if (el('q').value !== (find[place()] || '')) { el('q').value = find[place()] || ''; }
    el('q').placeholder = t(place() === 'people' ? 'ui_search_people' : 'ui_search');
    ({ dealer: drawDealer, garage: drawGarage, vehicles: drawVehicles, sources: drawSources, places: drawPlaces, people: drawPeople, general: drawGeneral })[place()]();
}
function reset() {
    dirty = {};
    armed = '';
    if (tab === 'admin' && sub === 'general') { pick.switches = SWITCHES.filter(function (key) { return S.cfg[key]; }); }
    if (tab === 'admin' && (sub === 'vehicles' || sub === 'places')) { select(sel[sub]); }
    el('list').scrollTop = 0;
    el('right').scrollTop = 0;
}
function setCatalog(data) {
    var i;
    CAT = list(data);
    BYKEY = {};
    for (i = 0; i < CAT.length; i++) { BYKEY[CAT[i].key] = CAT[i]; }
}
function setState(data) {
    S = data;
    if (data.tab === 'auto') {
        tab = list(S.offers).length ? 'garage' : S.place && S.place.dealer && (!S.place.garage || !list(S.owned).length) ? 'dealer' : 'garage';
        if (S.admin && !S.place && !CAT.length) { tab = 'admin'; sub = 'general'; }
        reset();
    }
}

var actions = {
    close: function () { send('close'); },
    tab: function (d) { tab = d('t'); reset(); draw(); },
    sub: function (d) { sub = d('t'); reset(); draw(); },
    select: function (d) {
        var id = d('id'), chosen;
        if (place() === 'people') { dirty = {}; send('look', { sid: id }); return; }
        if (place() === 'sources') {
            chosen = pick.sources = list(pick.sources);
            if (has(chosen, id)) { chosen.splice(chosen.indexOf(id), 1); } else if (chosen.length < MAXROWS) { chosen.push(id); }
        } else {
            select(/^\d+$/.test(id) ? parseInt(id, 10) : id);
            el('right').scrollTop = 0;
        }
        draw();
    },
    tile: function (d) {
        var group = d('g'), id = d('v'), chosen = list(pick[group]);
        if (group === 'kind' || group === 'service') { chosen = [id]; } else if (has(chosen, id)) { chosen.splice(chosen.indexOf(id), 1); } else { chosen.push(id); }
        pick[group] = chosen;
        draw();
    },
    color: function (d) { color = parseInt(d('v'), 10); draw(); },
    buy: function (d) { send('buy', { key: d('k'), price: BYKEY[d('k')].price, color: color }); },
    act: function (d) { send(d('n'), { id: parseInt(d('id'), 10) }); },
    price: function (d) { send(d('n'), { id: parseInt(d('id'), 10), price: parseInt(d('p'), 10) }); },
    service: function (d) { send('service', { key: d('k') }); },
    rename: function (d) { send('rename', { id: parseInt(d('id'), 10), name: value('name') }); dirty = {}; },
    keyadd: function (d) { send('keyadd', { id: parseInt(d('id'), 10), sid: d('sid') }); },
    keydel: function (d) { send('keydel', { id: parseInt(d('id'), 10), sid: d('sid') }); },
    offer: function (d) { send('offer', { id: parseInt(d('id'), 10), sid: d('sid'), price: M.free ? 0 : number('price') }); },
    answer: function (d) { send('answer', { id: parseInt(d('id'), 10), price: parseInt(d('p'), 10), yes: d('v') === '1' }); },
    admin: function (d) { send(d('n'), { id: parseInt(d('id'), 10) }); },
    slotdel: function (d) { send('slotdel', { id: parseInt(d('id'), 10), index: parseInt(d('i'), 10) }); },
    pladd: function () { send('pladd', { name: value('plname') }); delete dirty.f_plname; },
    plsave: function (d) { send('plsave', { id: parseInt(d('id'), 10), name: value('pname'), model: value('pmodel'), kind: pick.kind[0], cats: list(pick.cats) }); },
    slots: function () { slotsOn = !slotsOn; send('slots', { on: slotsOn }); draw(); },
    pickall: function () { pick.sources = sourceRows().slice(0, MAXROWS).map(function (item) { return item.key; }); draw(); },
    picknone: function () { pick.sources = []; draw(); },
    vadd: function () { send('vadd', { price: number('sprice'), keys: list(pick.sources) }); if (number('sprice') >= 0) { pick.sources = []; } },
    vsave: function (d) {
        var entry = BYKEY[d('k')], group = value('vcat');
        send('vsave', { key: d('k'), name: value('vname'), cat: group === entry.group ? entry.cat : group, price: number('vprice'), model: value('vmodel'), service: pick.service[0] === '1', jobs: list(pick.jobs), ranks: value('vranks').split(',').map(function (rank) { return rank.trim(); }).filter(Boolean) });
    },
    vdel: function (d) { send('vdel', { key: d('k') }); },
    give: function (d) { send('give', { sid: d('sid'), key: d('k') }); },
    general: function () {
        var data = {}, i;
        for (i = 0; i < NUMBERS.length; i++) { data[NUMBERS[i]] = number(NUMBERS[i]); }
        for (i = 0; i < SWITCHES.length; i++) { data[SWITCHES[i]] = has(pick.switches, SWITCHES[i]); }
        send('general', data);
    }
};

document.addEventListener('click', function (event) {
    var node = event.target, id;
    while (node && node !== document) {
        if (node.getAttribute && node.getAttribute('data-a')) {
            if (node.disabled) { return; }
            id = node.getAttribute('data-c');
            if (id && armed !== id) {
                armed = id;
                draw();
                setTimeout(function () { if (armed === id) { armed = ''; draw(); } }, 3000);
                return;
            }
            armed = '';
            actions[node.getAttribute('data-a')](function (name) { return node.getAttribute('data-' + name); });
            return;
        }
        node = node.parentNode;
    }
}, false);
document.addEventListener('input', function (event) {
    var node = event.target;
    if (node.id === 'q') { find[place()] = node.value; el('list').scrollTop = 0; draw(); return; }
    dirty[node.id] = node.value;
    if (node.id === 'f_give') { draw(); }
}, false);
document.addEventListener('keydown', function (event) { if (event.keyCode === 9) { document.body.className = 'keys'; } }, false);
document.addEventListener('mousedown', function () { document.body.className = ''; }, false);
document.addEventListener('contextmenu', function (event) { event.preventDefault(); }, false);

window.AG = {
    init: function (data) {
        if (started) { return; }
        started = true;
        L = data.lang;
        M = data.money;
        slotsOn = data.slots;
        document.documentElement.style.fontSize = (10 * data.scale) + 'px';
        el('x').title = t('ui_close');
        el('q').title = t('ui_search');
        setCatalog(data.catalog);
        setState(data.state);
        draw();
    },
    catalog: function (data) { setCatalog(data); draw(); },
    state: function (data) { setState(data); draw(); },
    sources: function (data) { SRC = list(data); draw(); }
};

var knock = setInterval(function () {
    if (started) { clearInterval(knock); } else { send('ready'); }
}, 100);
}());
</script>
</body>
</html>
]==]
