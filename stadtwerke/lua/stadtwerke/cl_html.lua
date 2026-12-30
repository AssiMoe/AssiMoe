Stadtwerke.HTML = [==[<!DOCTYPE html>
<html lang="de">
<head>
<meta charset="utf-8">
<style>
* { margin: 0; padding: 0; -webkit-box-sizing: border-box; box-sizing: border-box; }
html, body { height: 100%; overflow: hidden; }
body { background: #fff; color: #161616; font-family: "IBM Plex Sans", "Segoe UI", "Helvetica Neue", Arial, sans-serif; font-size: 16px; line-height: 1.5; letter-spacing: .16px; -webkit-user-select: none; user-select: none; }
button { display: block; border: 1px solid transparent; border-radius: 0; background: #0f62fe; color: #fff; font: inherit; font-size: 14px; letter-spacing: .16px; text-align: left; cursor: pointer; }
button:hover { background: #0050e6; }
button:active { background: #002d9c; }
button:focus { outline: 2px solid #0f62fe; outline-offset: 1px; }
button.dark { background: #161616; }
button.dark:hover { background: #525252; }
button[disabled], button[disabled]:hover { background: #e0e0e0; color: #6f6f6f; cursor: default; }
#top { position: absolute; left: 0; right: 0; top: 0; height: 48px; padding-left: 32px; border-bottom: 1px solid #e0e0e0; font-size: 14px; line-height: 47px; }
#top b { font-weight: 600; }
#close { position: absolute; right: 0; top: 0; width: 48px; height: 47px; background: #fff; color: #161616; font-size: 24px; line-height: 45px; text-align: center; }
#close:hover { background: #e0e0e0; }
#head { position: absolute; left: 32px; right: 32px; top: 72px; }
h1 { font-size: 42px; font-weight: 300; line-height: 1.2; letter-spacing: 0; }
#sub { color: #525252; }
#tabs { position: absolute; left: 32px; right: 32px; top: 164px; height: 49px; border-bottom: 1px solid #e0e0e0; }
#tabs button { float: left; height: 49px; padding: 0 20px; background: #fff; border: 0; border-bottom: 1px solid #e0e0e0; color: #525252; }
#tabs button:hover { background: #f4f4f4; }
#tabs button.on { border-bottom: 2px solid #0f62fe; color: #161616; font-weight: 600; }
#body { position: absolute; left: 0; right: 0; top: 213px; bottom: 0; padding: 24px 32px 32px; overflow-x: hidden; overflow-y: auto; }
.alone #tabs { display: none; }
.alone #body { top: 164px; }
.group { clear: both; padding: 0 0 12px; font-size: 14px; }
.grid { margin: 0 0 24px; border-left: 1px solid #e0e0e0; border-top: 1px solid #e0e0e0; overflow: hidden; }
.tile { position: relative; float: left; width: 33.333%; height: 178px; border-right: 1px solid #e0e0e0; border-bottom: 1px solid #e0e0e0; }
.tile.on { background: #f4f4f4; }
.tile h2 { padding: 16px 16px 0; font-size: 20px; font-weight: 400; line-height: 1.4; }
.tile p { padding: 0 16px; color: #525252; font-size: 14px; }
.tile .stock { position: absolute; left: 16px; bottom: 56px; font-size: 32px; font-weight: 300; line-height: 1.2; }
.tile .stock small, .tile .hand { color: #525252; font-size: 14px; font-weight: 400; }
.tile .hand { position: absolute; right: 16px; bottom: 60px; color: #0043ce; font-weight: 600; }
.tile button { position: absolute; bottom: 0; left: 0; width: 100%; height: 48px; padding: 0 16px; }
.tile.on button { width: 50%; }
.tile.on button.dark { left: 50%; }
table { width: 100%; border-collapse: collapse; }
th { height: 48px; padding: 0 16px; background: #e0e0e0; font-size: 14px; font-weight: 600; text-align: left; }
td { height: 64px; padding: 0 16px; border-bottom: 1px solid #e0e0e0; font-size: 14px; }
tr.on td { background: #f4f4f4; }
td.act { width: 200px; padding: 0; }
td.act button { width: 100%; height: 48px; padding: 0 16px; }
td.act span { padding: 0 16px; color: #525252; }
td.act span.mine { color: #0043ce; font-weight: 600; }
.empty { padding: 48px 0; color: #525252; font-size: 20px; font-weight: 300; }
</style>
</head>
<body>
<div id="top"><b>Stadtwerke</b><button id="close" aria-label="Schließen">&#215;</button></div>
<div id="head"><h1 id="title"></h1><div id="sub"></div></div>
<div id="tabs"><button id="tab-items">Kofferraum</button><button id="tab-orders">Aufträge</button></div>
<div id="body"></div>
<script>
var data = null, tab = "items";
function el(tag, cls, text) {
    var node = document.createElement(tag);
    if (cls) node.className = cls;
    if (text !== undefined) node.textContent = text;
    return node;
}
function button(text, action, value, cls) {
    var node = el("button", cls, text);
    node.onclick = function () { sw.send(action, String(value)); };
    return node;
}
function tile(item) {
    var node = el("div", item.held ? "tile on" : "tile");
    node.appendChild(el("h2", "", item.name));
    node.appendChild(el("p", "", item.info));
    var stock = el("div", "stock", item.stock + " ");
    stock.appendChild(el("small", "", "von " + item.max));
    node.appendChild(stock);
    if (item.held) node.appendChild(el("div", "hand", item.max > 1 ? item.held + " in der Hand" : "In der Hand"));
    var take = button("Nehmen", "take", item.id);
    take.disabled = !item.free;
    node.appendChild(take);
    if (item.held) node.appendChild(button("Zurücklegen", "back", "", "dark"));
    return node;
}
function drawItems(body) {
    var groups = [["Werkzeug", false], ["Absperrungen", true]];
    for (var g = 0; g < groups.length; g++) {
        var grid = el("div", "grid");
        for (var i = 0; i < data.items.length; i++) {
            if (data.items[i].barrier === groups[g][1]) grid.appendChild(tile(data.items[i]));
        }
        body.appendChild(el("div", "group", groups[g][0]));
        body.appendChild(grid);
    }
}
function drawOrders(body) {
    if (!data.orders.length) {
        body.appendChild(el("div", "empty", "Keine Störungen gemeldet."));
        return;
    }
    var table = el("table"), head = el("tr"), titles = ["Störung", "Entfernung", "Werkzeug", "Lohn", ""];
    for (var t = 0; t < titles.length; t++) head.appendChild(el("th", "", titles[t]));
    table.appendChild(head);
    for (var i = 0; i < data.orders.length; i++) {
        var order = data.orders[i], row = el("tr", order.mine ? "on" : ""), act = el("td", "act");
        row.appendChild(el("td", "", order.name));
        row.appendChild(el("td", "", order.distance + " m"));
        row.appendChild(el("td", "", order.tool));
        row.appendChild(el("td", "", order.pay));
        if (order.mine) act.appendChild(el("span", "mine", "Dein Auftrag"));
        else if (order.worker) act.appendChild(el("span", "", "Bei " + order.worker));
        else act.appendChild(button("Annehmen", "claim", order.id));
        row.appendChild(act);
        table.appendChild(row);
    }
    body.appendChild(table);
}
function draw() {
    var body = document.getElementById("body"), top = body.scrollTop, items = data.items && tab === "items";
    document.body.className = data.items ? "" : "alone";
    document.getElementById("title").textContent = items ? "Kofferraum" : "Aufträge";
    document.getElementById("sub").textContent = items ? "Du trägst immer nur eine Sorte. Was du in der Hand hast, legst du beim Wechsel zurück." : "Ein angenommener Auftrag ist für dich reserviert.";
    document.getElementById("tab-items").className = items ? "on" : "";
    document.getElementById("tab-orders").className = items ? "" : "on";
    body.innerHTML = "";
    if (items) drawItems(body); else drawOrders(body);
    body.scrollTop = top;
}
function render(next) { data = next; draw(); }
document.getElementById("close").onclick = function () { sw.send("close", ""); };
document.getElementById("tab-items").onclick = function () { tab = "items"; draw(); };
document.getElementById("tab-orders").onclick = function () { tab = "orders"; draw(); };
(function ready() {
    if (window.sw && sw.send) sw.send("ready", ""); else setTimeout(ready, 50);
})();
</script>
</body>
</html>]==]
