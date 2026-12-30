return [==[<!DOCTYPE html>
<html lang="de">
<head>
<meta charset="utf-8">
<style>
* { margin: 0; padding: 0; -webkit-box-sizing: border-box; box-sizing: border-box; }
html, body { height: 100%; overflow: hidden; background: transparent; }
body { color: #000; font-family: "Helvetica Neue", Arial, sans-serif; font-size: 16px; line-height: 20px; -webkit-user-select: none; user-select: none; }
button { border: 0; background: #efefef; color: #000; font: inherit; font-weight: 500; cursor: pointer; }
button:hover { background: #e2e2e2; }
button:focus, input:focus { outline: 2px solid #000; outline-offset: 2px; }
::-webkit-scrollbar { width: 8px; }
::-webkit-scrollbar-thumb { background: #afafaf; border-radius: 4px; }
#card { position: absolute; left: 0; right: 0; top: 0; bottom: 0; overflow: hidden; background: #fff; border-radius: 16px; }
#card h1 { position: absolute; left: 24px; top: 20px; font-size: 24px; font-weight: 700; line-height: 32px; }
#card h1 span { margin-left: 8px; color: #5e5e5e; font-weight: 400; }
#close { position: absolute; right: 16px; top: 16px; width: 40px; height: 40px; border-radius: 20px; font-size: 24px; line-height: 40px; }
#list { position: absolute; left: 0; right: 0; top: 72px; bottom: 80px; overflow-x: hidden; overflow-y: auto; }
#list button { display: block; position: relative; width: 100%; height: 56px; padding: 0 24px 0 76px; background: transparent; overflow: hidden; text-align: left; text-overflow: ellipsis; white-space: nowrap; }
#list button:hover { background: #f3f3f3; }
#list button.on { background: #000; color: #fff; }
#list button:focus { outline-offset: -4px; }
#list button.on:focus { outline-color: #fff; }
#list i { position: absolute; left: 24px; top: 10px; width: 36px; height: 36px; border-radius: 18px; background: #efefef; }
#list img { position: absolute; left: 50%; top: 50%; -webkit-transform: translate(-50%, -50%); transform: translate(-50%, -50%); }
#list p { padding: 24px; color: #5e5e5e; line-height: 24px; }
.pill { height: 48px; border-radius: 24px; }
.main { background: #000; color: #fff; }
.main:hover { background: #282828; }
#here { position: absolute; left: 24px; right: 24px; bottom: 16px; width: 332px; }
#edit { display: none; position: absolute; left: 0; right: 0; bottom: 0; height: 416px; padding: 20px 24px; background: #fff; border-top: 1px solid #e2e2e2; }
.editing #edit { display: block; }
.editing #here { display: none; }
.editing #list { bottom: 416px; }
#edit h2 { font-size: 20px; font-weight: 700; line-height: 28px; }
#edit p { margin-bottom: 12px; color: #5e5e5e; font-size: 14px; }
#name { width: 100%; height: 48px; padding: 0 16px; border: 0; border-radius: 0; background: #efefef; color: #000; font: inherit; }
#icons { height: 200px; margin: 12px -2px; overflow: hidden; }
#icons button { float: left; width: 33.6px; height: 33.3px; border-radius: 8px; background: transparent; }
#icons button:hover { background: #efefef; }
#icons button:focus { outline-offset: -2px; }
#icons button.on { background: #000; }
#icons img { display: block; margin: 0 auto; }
#buttons .pill { float: left; width: 48%; margin-right: 4%; }
#buttons .pill:last-child { margin-right: 0; }
#buttons.three .pill { width: 30.6%; }
#buttons .sure { background: #000; color: #fff; }
</style>
</head>
<body>
<div id="card">
<h1>Blips<span id="count"></span></h1>
<button id="close" aria-label="Schließen">&#215;</button>
<div id="list"></div>
<button id="here" class="pill main">Blip an meiner Position</button>
<div id="edit">
<h2 id="title"></h2>
<p id="hint"></p>
<input id="name" type="text" maxlength="50" placeholder="Name" aria-label="Name">
<div id="icons"></div>
<div id="buttons"></div>
</div>
</div>
<script>
var blips = [], icons = [], current = null;
function id(name) { return document.getElementById(name); }
function el(tag, cls, text) {
    var node = document.createElement(tag);
    if (cls) node.className = cls;
    if (text !== undefined) node.textContent = text;
    return node;
}
function button(text, click, cls) {
    var node = el("button", cls, text);
    node.onclick = click;
    return node;
}
function image(data) {
    var node = el("img");
    node.src = "data:image/png;base64," + data;
    node.alt = "";
    return node;
}
function send(action, value) { bm.send(action, JSON.stringify(value || {})); }

function row(blip) {
    var node = button("", function () { send("select", { id: blip.id }); }, current && current.id === blip.id ? "on" : "");
    var circle = el("i");
    circle.appendChild(image(blip.image));
    node.appendChild(circle);
    node.appendChild(document.createTextNode(blip.name));
    return node;
}
function drawList() {
    var list = id("list"), top = list.scrollTop;
    list.innerHTML = "";
    id("count").textContent = blips.length;
    if (!blips.length) list.appendChild(el("p", "", "Noch keine Blips. Ein Rechtsklick auf die Karte setzt den ersten."));
    for (var i = 0; i < blips.length; i++) list.appendChild(row(blips[i]));
    list.scrollTop = top;
}
function iconButton(icon) {
    var node = button("", function () { current.icon = icon.path; drawIcons(); }, icon.path === current.icon ? "on" : "");
    node.setAttribute("aria-label", icon.path.replace(/^.*\/|\.png$/g, ""));
    node.appendChild(image(icon.image));
    return node;
}
function drawIcons() {
    var box = id("icons"), known = false, i;
    box.innerHTML = "";
    for (i = 0; i < icons.length; i++) known = known || icons[i].path === current.icon;
    if (!known) box.appendChild(iconButton({ path: current.icon, image: current.image }));
    for (i = 0; i < icons.length - (known ? 0 : 1); i++) box.appendChild(iconButton(icons[i]));
}
function save() {
    var name = id("name").value.replace(/^\s+|\s+$/g, "");
    if (!name) return id("name").focus();
    send("save", { name: name, icon: current.icon });
}
function drawEdit() {
    var buttons = id("buttons"), remove;
    id("card").className = current ? "editing" : "";
    if (!current) return;
    id("title").textContent = current.id ? "Blip bearbeiten" : "Neuer Blip";
    id("hint").textContent = "Rechtsklick auf die Karte verschiebt ihn.";
    buttons.innerHTML = "";
    buttons.className = current.id ? "three" : "";
    buttons.appendChild(button("Speichern", save, "pill main"));
    if (current.id) {
        remove = button("Löschen", function () {
            if (remove.textContent === "Sicher?") return send("remove");
            remove.textContent = "Sicher?";
            remove.className = "pill sure";
        }, "pill");
        buttons.appendChild(remove);
    }
    buttons.appendChild(button("Abbrechen", function () { send("cancel"); }, "pill"));
    drawIcons();
}
function setup(list) { icons = list; }
function render(list) { blips = list; drawList(); }
function edit(blip) {
    current = blip.icon ? blip : null;
    id("name").value = current ? current.name : "";
    drawEdit();
    drawList();
    if (current) id("name").focus();
}
id("close").onclick = function () { send("close"); };
id("here").onclick = function () { send("here"); };
id("name").onkeydown = function (event) { if (event.keyCode === 13) save(); };
(function ready() {
    if (window.bm && bm.send) send("ready"); else setTimeout(ready, 50);
})();
</script>
</body>
</html>]==]
