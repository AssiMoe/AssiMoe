-- Symbole: Material Design Icons von Pictogrammers, Apache License 2.0, github.com/Templarian/MaterialDesign
Stadtwerke.HTML = [==[<!DOCTYPE html>
<html lang="de">
<head>
<meta charset="utf-8">
<style>
* { margin: 0; padding: 0; -webkit-box-sizing: border-box; box-sizing: border-box; }
html, body { height: 100%; overflow: hidden; }
body { background: #f26a0f; color: #17191a; font-family: Bahnschrift, "DIN Alternate", "Segoe UI", Arial, sans-serif; font-size: 16px; line-height: 1.35; -webkit-user-select: none; user-select: none; }
button { border: 0; border-radius: 0; background: #17191a; color: #fff; font: inherit; font-weight: 600; cursor: pointer; }
button:hover { background: #3b4043; }
button:focus, input:focus { outline: 3px solid #1a5fb4; outline-offset: 1px; }
button[disabled], button[disabled]:hover { background: #55595b; color: #b9bdbf; cursor: default; }
svg { display: block; }
::-webkit-scrollbar { width: 10px; }
::-webkit-scrollbar-track { background: transparent; }
::-webkit-scrollbar-thumb { background: #17191a; }

#head { position: absolute; left: 32px; right: 0; top: 0; height: 88px; }
#head h1 { position: absolute; left: 0; top: 17px; font-size: 38px; font-weight: 700; line-height: 1; }
#head p { position: absolute; left: 0; top: 57px; font-size: 15px; line-height: 1; }
#tabs { position: absolute; right: 88px; bottom: 0; }
#tabs button { float: left; height: 56px; margin-left: 4px; padding: 0 22px; background: transparent; color: #17191a; font-size: 18px; }
#tabs button:hover { background: #ff8a3c; }
#tabs button.on { background: #17191a; color: #fff; }
#tabs b { display: inline-block; min-width: 24px; margin-left: 8px; padding: 0 6px; background: #c8102e; color: #fff; line-height: 24px; text-align: center; }
#close { position: absolute; right: 16px; top: 20px; width: 48px; height: 48px; background: transparent; color: #17191a; font-size: 34px; line-height: 44px; }
#close:hover { background: #ff8a3c; }
#body { position: absolute; left: 0; right: 0; top: 88px; bottom: 28px; background: #2a2d2f; }
.bar { position: absolute; bottom: 0; width: 50%; height: 28px; }
#left { left: 0; background: -webkit-repeating-linear-gradient(135deg, #c8102e 0, #c8102e 28px, #fff 28px, #fff 56px); background: repeating-linear-gradient(-45deg, #c8102e 0, #c8102e 28px, #fff 28px, #fff 56px); }
#right { right: 0; background: -webkit-repeating-linear-gradient(45deg, #c8102e 0, #c8102e 28px, #fff 28px, #fff 56px); background: repeating-linear-gradient(45deg, #c8102e 0, #c8102e 28px, #fff 28px, #fff 56px); }
.scroll { position: absolute; left: 0; right: 0; top: 0; bottom: 0; overflow-x: hidden; overflow-y: auto; }
.empty { padding-top: 130px; color: #fff; font-size: 30px; text-align: center; }
.empty small { display: block; margin-top: 8px; color: #b9bdbf; font-size: 17px; }

.foam { bottom: 76px; padding: 20px 20px 0 32px; }
.slot { float: left; width: 33.333%; height: 50%; min-height: 206px; padding: 0 12px 20px 0; }
.slot > div { position: relative; height: 100%; }
.hole { position: absolute; left: 0; right: 0; top: 0; bottom: 64px; background: #1d1f21; -webkit-box-shadow: inset 0 5px 0 #121415, inset 0 -2px 0 #3b4043; box-shadow: inset 0 5px 0 #121415, inset 0 -2px 0 #3b4043; }
.icons { position: absolute; left: 0; right: 0; top: 50%; text-align: center; font-size: 0; }
.icons svg { display: inline-block; margin: 0 3px; }
.plate { position: absolute; left: 0; right: 0; bottom: 0; height: 64px; padding: 11px 128px 0 14px; background: #fff; }
.plate b { display: block; overflow: hidden; font-size: 19px; line-height: 1.15; text-overflow: ellipsis; white-space: nowrap; }
.plate span { color: #4a4f52; font-size: 14px; }
.plate button { position: absolute; right: 0; top: 0; width: 112px; height: 64px; background: #f26a0f; color: #17191a; font-size: 17px; }
.plate button:hover { background: #ff8a3c; }
.plate button[disabled], .plate button[disabled]:hover { background: #d5d8d9; color: #5f6467; }
#hand { position: absolute; left: 0; right: 0; bottom: 0; height: 76px; padding: 0 32px; background: #17191a; color: #fff; }
#hand svg { float: left; margin: 14px 16px 0 0; }
#hand p { padding-top: 16px; color: #b9bdbf; font-size: 14px; }
#hand b { color: #fff; font-size: 20px; line-height: 1.1; }
#hand button { position: absolute; right: 32px; top: 14px; height: 48px; padding: 0 24px; background: #fff; color: #17191a; }
#hand button:hover { background: #d5d8d9; }

.forms { padding: 28px 8px 8px 32px; }
.form { position: relative; float: left; width: 31.4%; height: 446px; margin: 0 1.9% 24px 0; background: #fff; }
.form i { position: absolute; top: 14px; width: 14px; height: 14px; border-radius: 50%; background: #2a2d2f; }
.form h2 { position: absolute; left: 20px; right: 20px; top: 40px; padding-bottom: 8px; border-bottom: 3px solid #17191a; font-size: 22px; line-height: 1; }
.form h2 span { float: right; font-weight: 400; }
.form h3 { position: absolute; left: 88px; right: 20px; top: 92px; font-size: 25px; line-height: 1.1; }
.form h3 small { display: block; margin-top: 4px; color: #c8102e; font-size: 15px; }
.form .kind { position: absolute; left: 20px; top: 88px; width: 56px; height: 56px; padding: 8px; background: #f26a0f; }
.form table { position: absolute; left: 20px; top: 164px; width: 100%; border-collapse: collapse; }
.form table { right: 20px; width: -webkit-calc(100% - 40px); width: calc(100% - 40px); }
.form td { width: 50%; height: 62px; padding: 7px 10px 0; border: 1px solid #17191a; font-size: 18px; vertical-align: top; }
.form td small, .sign small { display: block; color: #4a4f52; font-size: 13px; }
.sign { position: absolute; left: 20px; right: 20px; top: 300px; height: 62px; border-bottom: 1px solid #17191a; }
.sign span { display: block; overflow: hidden; color: #1a3f9c; font-family: "Segoe Script", "Segoe Print", cursive; font-size: 24px; line-height: 1.5; text-overflow: ellipsis; white-space: nowrap; }
.form button { position: absolute; left: 0; right: 0; bottom: 0; width: 100%; height: 60px; font-size: 19px; }
.stamp { position: absolute; right: 24px; bottom: 16px; padding: 5px 14px; border: 3px solid #c8102e; color: #c8102e; font-size: 21px; font-weight: 700; -webkit-transform: rotate(-6deg); transform: rotate(-6deg); }
.form.other { background: #d5d8d9; }
.other .kind { background: #aeb3b5; }
.other .stamp { border-color: #4a4f52; color: #4a4f52; }

#sub { position: absolute; left: 0; right: 0; top: 0; height: 52px; padding-left: 12px; background: #17191a; }
#sub button { float: left; height: 52px; padding: 4px 20px 0; border-bottom: 4px solid transparent; background: transparent; color: #b9bdbf; }
#sub button:hover { background: #2a2d2f; color: #fff; }
#sub button.on { border-bottom-color: #f26a0f; color: #fff; }
#page { position: absolute; left: 0; right: 0; top: 52px; bottom: 0; }
#list { right: 372px; background: #fff; }
#list table { width: 100%; border-collapse: collapse; table-layout: fixed; }
#list th { height: 48px; padding: 0 8px; border-bottom: 3px solid #17191a; font-size: 15px; text-align: left; }
#list td { height: 58px; padding: 0 8px; border-bottom: 1px solid #c3c7c9; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
#list th:first-child, #list td:first-child { padding-left: 32px; }
#list td svg { float: left; margin-right: 10px; }
#list .bad { color: #c8102e; font-weight: 600; }
#list .yes { font-weight: 600; }
#list .soft { color: #4a4f52; font-size: 14px; }
#list i { display: inline-block; width: 16px; height: 16px; margin-right: 10px; border: 1px solid #17191a; vertical-align: -2px; }
#list .act { padding-right: 12px; text-align: right; }
#list .act button { height: 40px; margin-left: 4px; padding: 0 11px; background: #e4e6e7; color: #17191a; font-size: 15px; }
#list .act button + button { width: 84px; padding: 0; }
#list .act button:hover { background: #c3c7c9; }
#list .act button.sure { background: #c8102e; color: #fff; }
#list .empty { padding: 120px 32px 0; color: #17191a; }
#list .empty small { color: #4a4f52; }
#side { position: absolute; right: 0; top: 0; bottom: 0; width: 372px; padding: 20px 24px 0; color: #fff; }
h2 { font-size: 20px; line-height: 1.2; }
#side p { padding-top: 8px; color: #b9bdbf; font-size: 15px; word-wrap: break-word; }
#side button, #save { background: #f26a0f; color: #17191a; }
#side button:hover, #save:hover { background: #ff8a3c; }
#side button[disabled], #side button[disabled]:hover, #save[disabled], #save[disabled]:hover { background: #55595b; color: #b9bdbf; }
#side .wide { width: 100%; height: 48px; margin-top: 16px; font-size: 17px; }
#props { left: 24px; right: 24px; top: 54px; bottom: 222px; }
#side #props button { display: block; width: 100%; height: 35px; margin-bottom: 2px; padding: 0 12px; background: #3b4043; color: #fff; font-size: 15px; font-weight: 400; text-align: left; }
#side #props button:hover { background: #55595b; }
#props svg { float: left; margin: 1px 12px 0 0; }
#path { position: absolute; left: 24px; right: 24px; bottom: 166px; height: 44px; }
#path input { float: left; width: 212px; height: 44px; padding: 0 10px; border: 0; border-radius: 0; background: #fff; color: #17191a; font: inherit; font-size: 14px; }
#path button { float: right; width: 108px; height: 44px; font-size: 15px; }
#new { position: absolute; left: 24px; right: 24px; bottom: 14px; height: 134px; }
#new p { height: 54px; padding: 6px 0; overflow: hidden; font-size: 14px; }
#new button { float: left; width: 32%; height: 48px; margin-right: 2%; font-size: 14px; }
#new button:last-child { margin-right: 0; }
#fields { top: 20px; bottom: 76px; padding: 0 16px 0 32px; }
#fields > div { float: left; width: 33.333%; padding: 0 24px 16px 3px; color: #fff; }
#fields label { display: block; position: relative; height: 50px; padding: 14px 104px 0 0; border-bottom: 1px solid #4a4f52; font-size: 15px; line-height: 1.2; }
#fields label.long { padding-top: 6px; }
#fields small { display: block; color: #ffb27d; font-size: 13px; }
#fields input { position: absolute; right: 3px; top: 6px; width: 92px; height: 38px; padding: 0 10px; border: 0; border-radius: 0; background: #fff; color: #17191a; font: inherit; text-align: right; }
#save { position: absolute; right: 32px; bottom: 14px; width: 324px; height: 48px; font-size: 17px; }
#note { display: none; position: absolute; left: 32px; bottom: 44px; width: 460px; padding: 14px 20px; background: #fff; border: 3px solid #17191a; font-size: 17px; text-align: center; }
</style>
</head>
<body>
<div id="head"><h1>Stadtwerke</h1><p>Störungsdienst</p><div id="tabs"></div><button id="close" aria-label="Schließen">&#215;</button></div>
<div id="body"></div>
<div id="left" class="bar"></div><div id="right" class="bar"></div>
<div id="note" role="status"></div>
<script>
var ICONS = {
    zange: "M9.4 12.2C9.4 12.2 11.7 15.3 13.8 17.4C14.7 18.3 15.6 18.9 16.3 19.4C17.1 19.9 17.3 21 16.6 21.7C16.2 22.1 15.5 22.3 15 22C14.2 21.6 13 20.8 11.7 19.6C9.6 17.5 7.3 14.4 7.3 14.4L9.4 12.2M12.2 9.4C12.2 9.4 15.3 11.7 17.4 13.8C18.3 14.7 18.9 15.6 19.4 16.3C19.9 17.1 21 17.3 21.7 16.6C22.1 16.2 22.3 15.5 22 15C21.6 14.2 20.8 13 19.6 11.7C17.5 9.6 14.4 7.3 14.4 7.3L12.2 9.4M10.4 5.5L7.6 2.7L4.1 2L3.6 2.5L5.9 4.8C6.4 4.7 6.9 4.8 7.3 5.2C7.9 5.8 7.9 6.7 7.3 7.3S5.8 7.9 5.2 7.3C4.8 6.9 4.7 6.3 4.8 5.8L2.5 3.6L2 4.1L2.7 7.6L5.5 10.4L6.9 13.2L8.8 11.3L7.8 9.5L9.4 7.9L11.3 8.8L13.2 6.9L10.4 5.5Z",
    lampe: "M7.05 2.81L6.5 3.34L5.11 1.92L3.87 3.16L5.28 4.58L4.58 5.28L3.16 3.87L1.92 5.11L3.34 6.5L2.81 7.05L16.95 21.19L17.5 20.66L18.89 22.08L20.13 20.84L18.72 19.43L19.42 18.72L20.84 20.13L22.08 18.9L20.66 17.5L21.19 16.95L7.05 2.81Z",
    rohrzange: "M16.17 5.63L14.06 7.78L11.91 5.63L16.17 1.41L19.69 4.92C20.86 6.09 20.86 8 19.69 9.19L16.17 5.63M4.83 12.7L7 14.81L10.5 11.3L8.39 9.19L4.83 12.7M15.47 7.78L19 11.3L17.58 12.7L16.88 12L6.23 22.59L3.42 19.78L11.91 11.3L7.69 7.03L9.8 4.92L14.06 9.19L15.47 7.78Z",
    pylone: "M17 15L18 19H21V22H3V19H6L7 15H17M15 8L16 12H8L9 8H15M13 1L14 5H10L11 1H13Z",
    schranke: "M2,3H22V13H18V21H16V13H8V21H6V13H2V3M18.97,11L20,9.97V7.15L16.15,11H18.97M13.32,11L19.32,5H16.5L10.5,11H13.32M7.66,11L13.66,5H10.83L4.83,11H7.66M5.18,5L4,6.18V9L8,5H5.18Z",
    warnleuchte: "M6,6.9L3.87,4.78L5.28,3.37L7.4,5.5L6,6.9M13,1V4H11V1H13M20.13,4.78L18,6.9L16.6,5.5L18.72,3.37L20.13,4.78M4.5,10.5V12.5H1.5V10.5H4.5M19.5,10.5H22.5V12.5H19.5V10.5M6,20H18A2,2 0 0,1 20,22H4A2,2 0 0,1 6,20M12,5A6,6 0 0,1 18,11V19H6V11A6,6 0 0,1 12,5Z",
    strom: "M11 15H6L13 1V9H18L11 23V15Z",
    laterne: "M14 3L13 1H11L10 3L5 6H7L8 14L10 16L10.5 17H9V23H15V17H13.5L14 16L16 14L17 6H19L14 3M14.16 13H9.84L9 6H15L14.16 13Z",
    wasser: "M2,5V13H4V11H10L12,9L10,7H4V5H2M20,5V7H12L14,9L12,11H20V13H22V5H20M12,13C12,13 10,15.17 10,16.5A2,2 0 0,0 12,18.5A2,2 0 0,0 14,16.5C14,15.17 12,13 12,13Z",
    tool: "M22.7,19L13.6,9.9C14.5,7.6 14,4.9 12.1,3C10.1,1 7.1,0.6 4.7,1.7L9,6L6,9L1.6,4.7C0.4,7.1 0.9,10.1 2.9,12.1C4.8,14 7.5,14.5 9.8,13.6L18.9,22.7C19.3,23.1 19.9,23.1 20.3,22.7L22.6,20.4C23.1,20 23.1,19.3 22.7,19Z"
};
var TABS = [["items", "Kofferraum"], ["orders", "Aufträge"], ["admin", "Verwaltung"]];
var PAGES = [["objects", "Anlagen"], ["cars", "Fahrzeuge"], ["jobs", "Jobs"], ["settings", "Einstellungen"]];
var FRAMES = {
    objects: '<div id="list" class="scroll"></div><div id="side"><h2>1. Prop aufstellen</h2><div id="props" class="scroll"></div><div id="path"><input type="text" maxlength="200" placeholder="Anderes Modell: Pfad" aria-label="Pfad zum Modell"><button>Aufstellen</button></div><div id="new"></div></div>',
    cars: '<div id="list" class="scroll"></div><div id="side"></div>',
    jobs: '<div id="list" class="scroll"></div><div id="side"><h2>Jobs zuweisen</h2><p>Zugewiesene Jobs dürfen an Kofferraum, Werkzeug und Aufträge und bekommen den Lohn.</p><p>Gehalt und Plätze vom Job Stadtwerke stehen unter Einstellungen.</p></div>',
    settings: '<div id="fields" class="scroll"></div><button id="save">Speichern</button>'
};
var data = null, tab = "", page = "objects", drawn = "", fields = "", noteTimer;
function id(name) { return document.getElementById(name); }
function el(tag, cls, text) {
    var node = document.createElement(tag);
    if (cls) node.className = cls;
    if (text !== undefined) node.textContent = text;
    return node;
}
function add(parent) {
    for (var i = 1; i < arguments.length; i++) if (arguments[i]) parent.appendChild(arguments[i]);
    return parent;
}
function button(text, click, cls) {
    var node = el("button", cls, text);
    node.onclick = click;
    return node;
}
function icon(name, fallback, size, color) {
    var ns = "http://www.w3.org/2000/svg", svg = document.createElementNS(ns, "svg"), path = document.createElementNS(ns, "path");
    svg.setAttribute("viewBox", "0 0 24 24");
    svg.setAttribute("width", size);
    svg.setAttribute("height", size);
    path.setAttribute("d", ICONS[name] || ICONS[fallback]);
    path.setAttribute("fill", color);
    svg.appendChild(path);
    return svg;
}
function act(action, value) { return function () { sw.send(action, String(value)); }; }
function manage(action, ent, value) { sw.manage(action, ent, value || ""); }

function slot(item) {
    var single = item.max > 10, total = single ? 1 : item.max, perRow = total > 5 ? Math.ceil(total / 2) : total;
    var size = total === 1 ? 92 : perRow > 4 ? 40 : total > 5 ? 48 : 58, rows = total > perRow ? 2 : 1;
    var icons = el("div", "icons"), plate = el("div", "plate"), take = button("Nehmen", act("take", item.id));
    for (var i = 0; i < total; i++) {
        if (i && i % perRow === 0) icons.appendChild(el("br"));
        icons.appendChild(icon(item.id, item.barrier ? "pylone" : "tool", size, i < item.stock ? "#f26a0f" : "#0b0c0d"));
    }
    icons.style.marginTop = -(size * rows / 2) + "px";
    take.disabled = !item.free;
    add(plate, el("b", "", item.name), el("span", "", item.max > 1 ? item.stock + " von " + item.max + " da" : item.info), take);
    return add(el("div", "slot"), add(el("div"), add(el("div", "hole"), icons), plate));
}
function drawItems(body) {
    var foam = el("div", "scroll foam"), hand = el("div"), held = null;
    for (var i = 0; i < data.items.length; i++) {
        foam.appendChild(slot(data.items[i]));
        if (data.items[i].held) held = data.items[i];
    }
    hand.id = "hand";
    if (held) add(hand, icon(held.id, held.barrier ? "pylone" : "tool", 48, "#f26a0f"));
    add(hand, add(el("p", "", "In der Hand"), el("br"), el("b", "", held ? (held.barrier ? held.held + " × " : "") + held.name : "Nichts")));
    if (held) hand.appendChild(button("Zurücklegen", act("back", "")));
    add(body, foam, hand);
}

function field(name, value) { return add(el("td"), el("small", "", name), document.createTextNode(value)); }
function form(order) {
    var node = el("div", order.worker && !order.mine ? "form other" : "form");
    var left = el("i"), right = el("i"), title = el("h2", "", "Arbeitsauftrag"), kind = el("div", "kind");
    left.style.left = "32%";
    right.style.right = "32%";
    title.insertBefore(el("span", "", "Nr. " + order.number), title.firstChild);
    add(node, left, right, title, add(kind, icon(order.kind, "tool", 40, "#17191a")));
    add(node, add(el("h3", "", order.name), el("small", "", "Störung gemeldet")));
    add(node, add(el("table"),
        add(el("tr"), field("Entfernung", order.distance + " m"), field("Dauer", order.time + " Sekunden")),
        add(el("tr"), field("Werkzeug", order.tool), field("Lohn", order.pay))));
    add(node, add(el("div", "sign"), el("small", "", "Angenommen von"), el("span", "", order.worker || "")));
    if (order.worker) node.appendChild(el("div", "stamp", order.mine ? "In Arbeit" : "Vergeben"));
    else node.appendChild(button("Unterschreiben", act("claim", order.id)));
    return node;
}
function drawOrders(body) {
    var forms = el("div", "scroll forms");
    for (var i = 0; i < data.orders.length; i++) forms.appendChild(form(data.orders[i]));
    if (!data.orders.length) add(forms, add(el("div", "empty", "Alles läuft."), el("small", "", "Neue Störungen landen hier als Auftrag.")));
    body.appendChild(forms);
}

function row(item) {
    var acts = el("td", "act"), state = el("td", item.broken ? "bad" : "", !item.broken ? "In Ordnung" : item.worker ? "Bei " + item.worker : "Gestört");
    var remove = button("Löschen", function () {
        if (remove.className) return manage("remove", item.id);
        remove.className = "sure";
        remove.textContent = "Sicher?";
    });
    add(acts, button("Hin", function () { manage("visit", item.id); }),
        button(item.broken ? "Beheben" : "Stören", function () { manage(item.broken ? "fix" : "break", item.id); }), remove);
    return add(el("tr"), el("td", "", item.number), add(el("td"), icon(item.kind, "tool", 24, "#17191a"), document.createTextNode(item.name)),
        state, el("td", "", item.distance + " m"), acts);
}
function drawTable(columns, items, toRow, emptyText, emptyHint) {
    var list = id("list"), top = list.scrollTop, table = el("table"), head = el("tr"), cell;
    list.innerHTML = "";
    if (!items.length) {
        add(list, add(el("div", "empty", emptyText), el("small", "", emptyHint)));
        return;
    }
    for (var c = 0; c < columns.length; c++) {
        cell = el("th", "", columns[c][0]);
        if (columns[c][1]) cell.style.width = columns[c][1] + "px";
        head.appendChild(cell);
    }
    table.appendChild(head);
    for (var i = 0; i < items.length; i++) table.appendChild(toRow(items[i]));
    list.appendChild(table);
    list.scrollTop = top;
}
function carRow(car) {
    return add(el("tr"), el("td", "yes", car.name), el("td", "soft", car.model),
        add(el("td", "act"), button("Entfernen", function () { manage("nocar", 0, car.model); })));
}
function jobRow(job) {
    var color = el("i");
    color.style.background = job.color;
    return add(el("tr"), add(el("td"), color, document.createTextNode(job.name)), el("td", "", job.players),
        el("td", job.on ? "yes" : "soft", job.on ? "Stadtwerke" : "Nicht zugewiesen"),
        add(el("td", "act"), button(job.on ? "Entziehen" : "Zuweisen", function () { manage("job", 0, job.command); })));
}
function propButton(prop) {
    var node = button("", function () { manage("spawn", 0, prop.model); });
    node.title = prop.model;
    return add(node, icon(prop.kind, "tool", 22, "#f26a0f"), document.createTextNode(prop.name));
}
function drawProps(props) {
    var input = id("path").getElementsByTagName("input")[0];
    function place() { if (input.value) manage("spawn", 0, input.value); }
    for (var i = 0; i < props.length; i++) id("props").appendChild(propButton(props[i]));
    id("path").getElementsByTagName("button")[0].onclick = place;
    input.onkeydown = function (event) { if (event.keyCode === 13) place(); };
}
function drawCar(side, car) {
    var node = button(car && car.known ? "Schon hinterlegt" : "Hinterlegen", function () { manage("car", car.id); }, "wide");
    node.disabled = !car || car.known;
    side.innerHTML = "";
    add(side, el("h2", "", "Fahrzeug hinterlegen"),
        el("p", "", car ? car.model : "Schau ein Fahrzeug an oder setz dich rein und öffne die Verwaltung noch mal."), node,
        el("p", "", "Sobald eins hinterlegt ist, haben nur noch hinterlegte Fahrzeuge einen Kofferraum. Sie müssen weiter einem Stadtwerker gehören."));
}
function kindButton(kind, prop) {
    var node = button(kind.name, function () { manage("add", prop.id, kind.id); });
    node.disabled = !prop;
    return node;
}
function drawNew(box, admin) {
    box.innerHTML = "";
    add(box, el("h2", "", "2. Als Anlage anlegen"), el("p", "", admin.prop ? admin.prop.model : "Stell ein Prop auf, oder schau eins an und öffne die Verwaltung noch mal."));
    for (var i = 0; i < admin.kinds.length; i++) box.appendChild(kindButton(admin.kinds[i], admin.prop));
}
function changed() {
    var values = {}, count = 0, inputs = id("fields").getElementsByTagName("input");
    for (var i = 0; i < inputs.length; i++) {
        if (inputs[i].value !== inputs[i].defaultValue) {
            values[inputs[i].id.substr(4)] = inputs[i].value;
            count++;
        }
    }
    id("save").disabled = !count;
    return values;
}
function setting(entry) {
    var label = el("label", entry.value !== entry.normal ? "long" : "", entry.name), input = el("input");
    input.id = "set-" + entry.id;
    input.type = "text";
    input.maxLength = 6;
    input.defaultValue = String(entry.value);
    input.title = "Erlaubt: " + entry.min + " bis " + entry.max;
    input.oninput = function () { input.value = input.value.replace(/\D/g, ""); changed(); };
    input.onchange = function () {
        input.value = input.value === "" ? input.defaultValue : Math.min(entry.max, Math.max(entry.min, Number(input.value)));
        changed();
    };
    if (entry.value !== entry.normal) label.appendChild(el("small", "", "Startwert " + entry.normal));
    return add(label, input);
}
function drawFields(settings) {
    var box = id("fields"), top = box.scrollTop, groups = [], titles = ["Betrieb", "Aufträge", "Kofferraum"], key;
    box.innerHTML = "";
    for (var g = 0; g < titles.length; g++) {
        groups[g] = add(el("div"), el("h2", "", titles[g]));
        box.appendChild(groups[g]);
    }
    for (var i = 0; i < settings.length; i++) {
        key = settings[i].id;
        groups[/\.stock$/.test(key) ? 2 : /\.(pay|time)$/.test(key) ? 1 : 0].appendChild(setting(settings[i]));
    }
    box.scrollTop = top;
    changed();
}
function openPage(name) { return function () { page = name; draw(); }; }
function drawAdmin(body) {
    var admin = data.admin, fresh = drawn !== "admin-" + page, next;
    if (fresh) {
        body.innerHTML = '<div id="sub"></div><div id="page">' + FRAMES[page] + "</div>";
        for (var i = 0; i < PAGES.length; i++) id("sub").appendChild(button(PAGES[i][1], openPage(PAGES[i][0]), PAGES[i][0] === page ? "on" : ""));
    }
    if (page === "objects") {
        if (fresh) drawProps(admin.props);
        drawTable([["Nr.", 76], ["Anlage", 170], ["Zustand"], ["Entfernung", 98], ["", 250]], admin.objects, row,
            "Noch keine Anlagen.", "Stell rechts ein Prop auf und leg es als Anlage an.");
        drawNew(id("new"), admin);
    } else if (page === "cars") {
        drawTable([["Fahrzeug", 230], ["Modell"], ["", 124]], admin.cars, carRow,
            "Alle Fahrzeuge erlaubt.", "Jedes Fahrzeug eines Stadtwerkers hat einen Kofferraum.");
        drawCar(id("side"), admin.car);
    } else if (page === "jobs") {
        drawTable([["Job"], ["Spieler", 84], ["Zugehörigkeit", 170], ["", 124]], admin.jobs, jobRow, "Keine Jobs.", "");
    } else {
        if (fresh) {
            id("save").onclick = function () { manage("set", 0, JSON.stringify(changed())); };
            fields = "";
        }
        next = JSON.stringify(admin.settings);
        // Nur bei neuen Werten neu aufbauen, sonst gehen halb getippte Zahlen verloren
        if (next !== fields) {
            fields = next;
            drawFields(admin.settings);
        }
    }
}

function choose(name) { return function () { tab = name; draw(); }; }
function draw() {
    var tabs = id("tabs"), body = id("body"), node, top = 0;
    if (!data[tab]) tab = data.items ? "items" : data.orders ? "orders" : "admin";
    tabs.innerHTML = "";
    for (var i = 0; i < TABS.length; i++) {
        if (!data[TABS[i][0]]) continue;
        node = button(TABS[i][1], choose(TABS[i][0]), TABS[i][0] === tab ? "on" : "");
        if (TABS[i][0] === "orders" && data.orders.length) node.appendChild(el("b", "", data.orders.length));
        tabs.appendChild(node);
    }
    if (tab === "admin") drawAdmin(body);
    else {
        if (drawn === tab) top = body.firstChild.scrollTop;
        body.innerHTML = "";
        if (tab === "items") drawItems(body); else drawOrders(body);
        body.firstChild.scrollTop = top;
    }
    drawn = tab === "admin" ? "admin-" + page : tab;
}
function render(next) { data = next; draw(); }
function show(name) { tab = name; }
function note(message) {
    var box = id("note");
    box.textContent = message.text;
    box.style.display = "block";
    clearTimeout(noteTimer);
    noteTimer = setTimeout(function () { box.style.display = "none"; }, 3500);
}
id("close").onclick = act("close", "");
(function ready() {
    if (window.sw && sw.send && sw.manage) sw.send("ready", ""); else setTimeout(ready, 50);
})();
</script>
</body>
</html>]==]
