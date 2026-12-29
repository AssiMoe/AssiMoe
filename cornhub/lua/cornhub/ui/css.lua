CornHub.CSS = [==[
:root { --bg: #000000; --surface: #1B1B1B; --raised: #2B2B2B; --line: #383838; --accent: #FF9900; --text: #FFFFFF; --muted: #A6A6A6; }
* { box-sizing: border-box; }
[hidden] { display: none !important; }
html { font-size: clamp(12px, 0.84vw, 30px); }
body { margin: 0; background: var(--bg); color: var(--text); font: 1rem/1.4 "Segoe UI", Inter, "Helvetica Neue", Arial, sans-serif; overflow-y: scroll; }
button, input { font: inherit; color: inherit; }
button { border: 0; background: none; padding: 0; cursor: pointer; }
:focus-visible { outline: 2px solid var(--accent); outline-offset: 2px; }
h1, h2, h3, p, fieldset { margin: 0; padding: 0; border: 0; min-width: 0; }
h1 { font-size: 1.75rem; font-weight: 700; line-height: 1.2; letter-spacing: -.015em; }
h1:focus { outline: 0; }
h2 { font-size: 1.25rem; font-weight: 700; line-height: 1.2; }
svg { display: block; width: 1em; height: 1em; }
::selection { background: var(--accent); color: #000000; }
::-webkit-scrollbar { width: 12px; }
::-webkit-scrollbar-track { background: var(--bg); }
::-webkit-scrollbar-thumb { background: var(--line); border: 3px solid var(--bg); }
::-webkit-scrollbar-thumb:hover { background: var(--accent); }

.wrap { width: 95%; max-width: 116rem; margin: 0 auto; }

header { position: sticky; top: 0; z-index: 5; background: var(--bg); }
.top { display: flex; align-items: center; gap: 2.5rem; height: 5.25rem; }
.logo svg { width: 15rem; height: 2.75rem; }
.logo:hover svg { transform: rotate(-1.5deg) scale(1.03); }
.search { flex: 1; display: flex; height: 3rem; background: var(--surface); border: 1px solid var(--line); border-radius: 4px; }
.search:focus-within { border-color: var(--accent); }
.search input { flex: 1; min-width: 0; padding: 0 1rem; background: none; border: 0; font-size: 1.0625rem; }
.search input:focus { outline: 0; }
.search input::placeholder { color: var(--muted); }
.search button { width: 4.5rem; display: grid; place-items: center; margin: -1px; background: var(--accent); color: #000000; font-size: 1.375rem; border-radius: 0 4px 4px 0; }
.search button:hover { background: #FFB13D; }
.tools { display: flex; gap: .5rem; }
.icon, .tools button { width: 3rem; height: 3rem; display: grid; place-items: center; font-size: 1.5rem; color: #D6D6D6; border-radius: 4px; }
.icon:hover, .tools button:hover { background: var(--raised); color: var(--text); }

nav { background: var(--surface); }
nav .wrap { display: flex; flex-wrap: wrap; gap: 0 2.25rem; }
nav button { position: relative; padding: .8rem 0; font-weight: 600; color: #D6D6D6; white-space: nowrap; }
nav button small { margin-left: .4rem; color: var(--muted); font-size: .8125rem; font-weight: 400; }
nav button::after { content: ""; position: absolute; right: 0; bottom: 0; left: 0; height: 3px; background: var(--accent); transform: scaleX(0); transition: transform .16s ease-out; }
nav button:hover { color: var(--text); }
nav button[aria-current] { color: var(--accent); }
nav button[aria-current]::after { transform: none; }
nav .push { margin-left: auto; }

main { padding: 1.5rem 0 3rem; min-height: calc(100vh - 12rem); }
.bar { display: flex; align-items: center; justify-content: space-between; gap: 2rem; margin-bottom: 1.25rem; }
#heading { overflow-wrap: anywhere; }
.joke { margin-top: .25rem; color: var(--muted); }
.sort { display: flex; flex-shrink: 0; gap: 1.5rem; }
.sort button { padding: .25rem 0; color: var(--muted); font-weight: 600; white-space: nowrap; border-bottom: 2px solid transparent; }
.sort button:hover { color: var(--text); }
.sort button[aria-pressed="true"] { color: var(--text); border-color: var(--accent); }

.grid { display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 1.25rem .75rem; align-items: start; }
.grid.fresh .card { animation: pop .3s cubic-bezier(.2, 1.5, .4, 1) backwards; animation-delay: calc(var(--i) * 22ms); }
.card { position: relative; display: block; min-width: 0; }
.thumb { position: relative; display: block; height: 0; padding-top: 56.25%; overflow: hidden; background: var(--surface); border-radius: 4px; }
.thumb > svg { position: absolute; top: 50%; left: 50%; width: 4rem; height: 4rem; margin: -2rem 0 0 -2rem; opacity: .3; }
.thumb img { position: absolute; top: 0; left: 0; width: 100%; height: 100%; object-fit: cover; }
.thumb::after { content: ""; position: absolute; top: 0; right: 0; bottom: 0; left: 0; border: 3px solid var(--accent); border-radius: 4px; opacity: 0; }
.card:hover .thumb::after { opacity: 1; }
.time { position: absolute; right: .5rem; bottom: .5rem; z-index: 1; padding: 0 .35rem; background: rgba(0, 0, 0, .85); color: var(--text); font-size: .8125rem; font-weight: 600; line-height: 1.5; border-radius: 2px; }
.open { display: -webkit-box; -webkit-box-orient: vertical; -webkit-line-clamp: 2; overflow: hidden; margin-top: .5rem; text-align: left; font-weight: 600; line-height: 1.3; overflow-wrap: anywhere; }
.open::after { content: ""; position: absolute; top: 0; right: 0; bottom: 0; left: 0; border-radius: 4px; }
.open:focus-visible { outline: 0; }
.open:focus-visible::after { outline: 3px solid var(--accent); outline-offset: 3px; }
.card:hover .open { color: var(--accent); }
.meta { display: flex; gap: .9rem; margin-top: .25rem; color: var(--muted); font-size: .875rem; }
.stat { display: inline-flex; align-items: center; gap: .35rem; }
.stat.good { margin-left: auto; color: var(--accent); font-weight: 600; }
.heart { position: absolute; top: .5rem; right: .5rem; z-index: 2; width: 2.25rem; height: 2.25rem; display: grid; place-items: center; background: rgba(0, 0, 0, .8); font-size: 1.125rem; border-radius: 4px; opacity: 0; }
.card:hover .heart, .heart:focus-visible, .heart[aria-pressed="true"] { opacity: 1; }
.heart:hover, .heart[aria-pressed="true"] { color: var(--accent); }
.ghost .thumb, .ghost i { animation: warm 1.1s ease-in-out infinite alternate; }
.ghost i { display: block; width: 80%; height: 1rem; margin-top: .6rem; background: var(--surface); border-radius: 2px; }
.ghost i + i { width: 40%; height: .75rem; }
.empty { padding: 4rem 1rem; text-align: center; color: var(--muted); font-size: 1.25rem; }
.empty svg { width: 8rem; height: 8rem; margin: 0 auto 1.25rem; }

.watch { display: grid; grid-template-columns: minmax(0, 1fr) 27rem; gap: 1.75rem; }
.screen { position: relative; height: 0; padding-top: 56.25%; background: #0D0D0D; }
.screen iframe { position: absolute; top: 0; left: 0; width: 100%; height: 100%; border: 0; }
.watch h1 { margin: 1rem 0 .75rem; font-size: 1.5rem; overflow-wrap: anywhere; }
.panel { display: flex; flex-wrap: wrap; align-items: center; gap: .75rem; }
.panel .count { margin-right: auto; color: var(--muted); }
.votes { display: flex; background: var(--raised); border-radius: 4px; }
.votes .btn + .btn { box-shadow: -1px 0 0 var(--line); }
.score { width: 9rem; color: var(--muted); font-size: .875rem; }
.score b { color: var(--text); font-weight: 600; }
.score i { display: block; height: 4px; margin-top: .3rem; background: var(--line); }
.score i span { display: block; height: 100%; background: var(--accent); transition: width .25s ease-out; }
.btn { display: inline-flex; align-items: center; justify-content: center; gap: .5rem; min-height: 2.75rem; padding: .5rem 1rem; background: var(--raised); font-weight: 600; border-radius: 4px; white-space: nowrap; }
.btn:hover { background: var(--line); }
.btn.on, .btn[aria-pressed="true"] { background: var(--accent); color: #000000; }
.btn.on:hover, .btn[aria-pressed="true"]:hover { background: #FFB13D; }
aside h2 { margin-bottom: .75rem; }
.side { display: grid; gap: .75rem; align-content: start; }
.side .card { min-height: 6.46875rem; padding-left: 12.25rem; }
.side .thumb { position: absolute; top: 0; left: 0; width: 11.5rem; height: 6.46875rem; padding: 0; }
.side .heart { right: auto; left: 8.75rem; }
.side .open { margin: 0; -webkit-line-clamp: 3; }
.side .meta { flex-wrap: wrap; gap: 0 .9rem; }
.side .stat.good { margin: 0; }

.form { display: grid; grid-template-columns: 2fr 3fr 9rem; gap: 1.25rem 1rem; padding: 1.25rem; margin-bottom: 1.25rem; background: var(--surface); border-radius: 4px; }
.form > label { display: grid; gap: .35rem; }
.form > label span, legend { padding: 0; color: var(--muted); font-size: .875rem; }
.form > label input { width: 100%; height: 2.75rem; padding: 0 .75rem; background: var(--bg); border: 1px solid var(--line); border-radius: 4px; }
.form > label input[readonly] { color: var(--muted); }
.form fieldset { grid-column: 1 / 3; }
.chips { display: flex; flex-wrap: wrap; gap: .5rem; margin-top: .35rem; }
.chips label { position: relative; display: block; }
.chips input { position: absolute; top: 0; left: 0; width: 100%; height: 100%; margin: 0; opacity: 0; cursor: pointer; }
.chips .btn { color: var(--text); font-size: 1rem; }
.chips input:hover + .btn { background: var(--line); }
.chips input:checked + .btn { background: var(--accent); color: #000000; }
.chips input:focus-visible + .btn { outline: 2px solid var(--accent); outline-offset: 2px; }
.submit { display: flex; flex-wrap: wrap; gap: .5rem; align-self: end; justify-self: end; justify-content: flex-end; }
.row { display: grid; grid-template-columns: 8rem minmax(0, 1fr) 9rem 6rem 11rem 14rem; gap: 1rem; align-items: center; padding: .5rem 0; border-bottom: 1px solid var(--surface); }
.row > span { color: var(--muted); }
.row > .name { color: var(--text); font-weight: 600; overflow-wrap: anywhere; }
.row .time { display: none; }

footer { padding: 1.25rem 0; background: var(--surface); color: var(--muted); font-size: .875rem; }
dialog { width: 54rem; max-width: 94vw; padding: 1.5rem; background: var(--surface); color: var(--text); border: 0; border-radius: 4px; }
dialog::backdrop { background: rgba(0, 0, 0, .8); }
dialog h3 { margin: 1.5rem 0 .75rem; font-size: 1rem; font-weight: 600; }
.switch { display: flex; align-items: center; justify-content: space-between; gap: 1rem; padding: .9rem 0; border-top: 1px solid var(--line); border-bottom: 1px solid var(--line); cursor: pointer; font-weight: 600; }
.switch input { -webkit-appearance: none; appearance: none; position: relative; width: 3.25rem; height: 1.75rem; margin: 0; background: #5A5A5A; border-radius: 1rem; cursor: pointer; transition: background .15s; }
.switch input::after { content: ""; position: absolute; top: .2rem; left: .2rem; width: 1.35rem; height: 1.35rem; background: var(--text); border-radius: 50%; transition: transform .15s; }
.switch input:checked { background: var(--accent); }
.switch input:checked::after { transform: translateX(1.5rem); }
.langs { display: grid; grid-template-columns: repeat(5, minmax(0, 1fr)); gap: .5rem; }
.langs .btn { padding: .5rem; font-weight: 400; }
.langs .btn[aria-pressed="true"] { font-weight: 600; }
#toast { position: fixed; left: 50%; bottom: 2rem; z-index: 20; padding: .85rem 1.25rem; background: var(--text); color: #000000; font-weight: 600; border-radius: 4px; opacity: 0; transform: translate(-50%, 1rem); transition: opacity .18s, transform .18s; pointer-events: none; }
#toast.show { opacity: 1; transform: translate(-50%, 0); }

#intro { position: fixed; top: 0; right: 0; bottom: 0; left: 0; z-index: 30; display: grid; place-items: center; overflow: hidden; background: #000000; cursor: pointer; animation: leave .35s 2.15s ease-in forwards; }
#intro > * { grid-area: 1 / 1; }
#kernel { width: 22vh; height: 22vh; animation: wiggle .9s linear forwards; }
#flash { width: 100%; height: 100%; background: #FFF3D2; opacity: 0; animation: flash .22s .88s ease-out; pointer-events: none; }
.bit { width: 11vh; height: 11vh; opacity: 0; animation: fly 1.1s .9s ease-out forwards; }
.bit.burst { position: fixed; z-index: 15; width: 4.5vh; height: 4.5vh; margin: -2.25vh 0 0 -2.25vh; animation: fly .9s ease-out forwards, leave .25s .6s forwards; pointer-events: none; }
#slam { animation: slam .32s 1.25s cubic-bezier(.5, 0, .9, .4) both; }
#slam svg { width: 131vh; max-width: 90vw; height: 24vh; animation: impact .4s 1.57s ease-out; }
#skip { align-self: end; margin-bottom: 4vh; color: #8C8C8C; }
@keyframes wiggle {
    0%, 15% { transform: rotate(0); }
    26% { transform: rotate(-9deg); }
    37% { transform: rotate(11deg) scale(1.03); }
    48% { transform: rotate(-15deg) scale(1.06); }
    58% { transform: rotate(17deg) scale(1.1); }
    67% { transform: rotate(-20deg) scale(1.15); }
    75% { transform: rotate(22deg) scale(1.2); }
    83% { transform: rotate(-24deg) scale(1.27); }
    90% { transform: rotate(22deg) scale(1.35); }
    96% { transform: rotate(-10deg) scale(1.5); opacity: 1; }
    100% { transform: scale(1.9); opacity: 0; }
}
@keyframes flash { 0% { opacity: .95; } 100% { opacity: 0; } }
@keyframes fly {
    0% { opacity: 1; transform: translate(0, 0) scale(.2); }
    40% { opacity: 1; transform: translate(var(--x), var(--y)) rotate(var(--r)) scale(var(--s)); }
    100% { opacity: 1; transform: translate(calc(var(--x) * var(--out)), calc(var(--y) * var(--out) + 10vh)) rotate(calc(var(--r) * 1.6)) scale(var(--s)); }
}
@keyframes slam { 0% { opacity: 0; transform: scale(8); } 40% { opacity: 1; } 100% { opacity: 1; transform: scale(1); } }
@keyframes impact { 0% { transform: scale(.88); } 25% { transform: scale(1.06) rotate(-1deg); } 50% { transform: scale(.98) rotate(.6deg); } 75% { transform: scale(1.01); } 100% { transform: none; } }
@keyframes leave { to { opacity: 0; } }
@keyframes pop { from { opacity: 0; transform: scale(.82); } }
@keyframes warm { from { opacity: 1; } to { opacity: .45; } }
@media (prefers-reduced-motion: reduce) {
    .grid.fresh .card, .ghost .thumb, .ghost i { animation: none; }
    .burst { display: none; }
}
]==]
