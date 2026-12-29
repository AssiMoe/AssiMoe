CornHub.CSS = [==[
:root { --bg: #000000; --surface: #1B1B1B; --raised: #2A2A2A; --accent: #FF9900; --text: #FFFFFF; --muted: #A8A8A8; }
* { box-sizing: border-box; }
[hidden] { display: none !important; }
html { font-size: clamp(12px, 0.84vw, 28px); }
body { margin: 0; background: var(--bg); color: var(--text); font: 1rem/1.4 Arial, "Helvetica Neue", Helvetica, sans-serif; overflow-y: scroll; }
button, input, select { font: inherit; color: inherit; }
button { border: 0; background: none; padding: 0; cursor: pointer; }
button:focus-visible, input:focus-visible, select:focus-visible { outline: 2px solid var(--accent); outline-offset: 2px; }
h1, h2, p { margin: 0; }
svg { display: block; width: 1em; height: 1em; }
::-webkit-scrollbar { width: 12px; }
::-webkit-scrollbar-track { background: #0D0D0D; }
::-webkit-scrollbar-thumb { background: #3A3A3A; border: 2px solid #0D0D0D; }
::-webkit-scrollbar-thumb:hover { background: var(--accent); }

.wrap { width: 92%; max-width: 110rem; margin: 0 auto; }
.logo { display: inline-flex; align-items: center; font-weight: 900; letter-spacing: -.05em; line-height: 1; white-space: nowrap; }
.logo svg { width: 1.45em; height: 1.45em; margin-right: .2em; }
.logo b { color: var(--accent); }

header { position: sticky; top: 0; z-index: 5; background: var(--bg); }
.top { display: flex; align-items: center; gap: 2rem; height: 5rem; }
.top .logo { font-size: 2.1rem; }
.search { flex: 1; display: flex; height: 2.9rem; }
.search input { flex: 1; min-width: 0; padding: 0 1.1rem; background: var(--surface); border: 1px solid #3A3A3A; border-right: 0; border-radius: 4px 0 0 4px; }
.search input::placeholder { color: var(--muted); }
.search input:focus { outline: 0; border-color: var(--accent); }
.search button { width: 4.4rem; display: grid; place-items: center; background: var(--accent); color: #000000; font-size: 1.35rem; border-radius: 0 4px 4px 0; }
.search button:hover { background: #FFB13D; }
.tools { display: flex; gap: .5rem; }
.tools button { width: 2.9rem; height: 2.9rem; display: grid; place-items: center; font-size: 1.4rem; background: var(--surface); border-radius: 4px; }
.tools button:hover { background: var(--accent); color: #000000; }

nav { background: var(--surface); border-bottom: 2px solid var(--accent); }
nav .wrap { display: flex; }
nav button { padding: .85rem 1.25rem; font-weight: 700; color: #D6D6D6; white-space: nowrap; }
nav button:hover { color: var(--accent); }
nav button[aria-current] { background: var(--accent); color: #000000; }
nav .push { margin-left: auto; }

main { padding: 1.4rem 0 2.5rem; min-height: calc(100vh - 13rem); }
.bar { display: flex; align-items: flex-end; justify-content: space-between; gap: 2rem; margin-bottom: 1.1rem; }
h1 { font-size: 1.55rem; line-height: 1.25; }
h1:focus { outline: 0; }
.joke { margin-top: .2rem; color: var(--muted); }
.sort { display: flex; background: var(--surface); border-radius: 4px; overflow: hidden; }
.sort button { padding: .55rem 1rem; color: var(--muted); font-weight: 700; white-space: nowrap; }
.sort button:hover { color: var(--text); }
.sort button[aria-pressed="true"] { background: var(--raised); color: var(--accent); }

.grid { display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 1.2rem .8rem; align-items: start; }
.card { display: block; width: 100%; text-align: left; }
.thumb { position: relative; display: block; height: 0; padding-top: 56.25%; overflow: hidden; background: var(--surface); }
.thumb > svg { position: absolute; top: 50%; left: 50%; width: 3.5rem; height: 3.5rem; margin: -1.75rem 0 0 -1.75rem; opacity: .35; }
.thumb img { position: absolute; top: 0; left: 0; width: 100%; height: 100%; object-fit: cover; transition: transform .25s ease-out; }
.thumb::after { content: ""; position: absolute; top: 0; right: 0; bottom: 0; left: 0; border: 3px solid var(--accent); opacity: 0; transition: opacity .12s; }
.card:hover .thumb img, .card:focus-visible .thumb img { transform: scale(1.08); }
.card:hover .thumb::after, .card:focus-visible .thumb::after { opacity: 1; }
.card:hover .title { color: var(--accent); }
.time { position: absolute; right: .4rem; bottom: .4rem; z-index: 1; padding: .1rem .4rem; background: rgba(0, 0, 0, .85); color: var(--text); font-size: .85rem; font-weight: 700; border-radius: 2px; }
.info { display: block; padding-top: .5rem; min-width: 0; }
.title { display: -webkit-box; -webkit-box-orient: vertical; -webkit-line-clamp: 2; overflow: hidden; font-weight: 700; line-height: 1.3; overflow-wrap: anywhere; }
.meta { display: flex; gap: 1rem; margin-top: .25rem; color: var(--muted); font-size: .9rem; }
.stat { display: inline-flex; align-items: center; gap: .35rem; }
.stat.good { color: var(--accent); }
.empty { padding: 5rem 1rem; text-align: center; color: var(--muted); font-size: 1.2rem; }
.empty svg { width: 6rem; height: 6rem; margin: 0 auto 1rem; }

.watch { display: grid; grid-template-columns: minmax(0, 1fr) 24rem; gap: 1.6rem; }
.screen { position: relative; height: 0; padding-top: 56.25%; background: #0D0D0D; }
.screen iframe { position: absolute; top: 0; left: 0; width: 100%; height: 100%; border: 0; }
.watch h1 { margin: 1rem 0 .7rem; overflow-wrap: anywhere; }
.panel { display: flex; align-items: center; gap: .6rem; padding: .8rem; background: var(--surface); }
.panel .count { margin-right: auto; color: var(--muted); }
.score { width: 10rem; margin-right: .6rem; color: var(--muted); font-size: .85rem; }
.score i { display: block; height: 4px; margin-top: .3rem; background: #4A4A4A; }
.score i b { display: block; height: 100%; background: var(--accent); }
.btn { display: inline-flex; align-items: center; justify-content: center; gap: .5rem; padding: .6rem 1rem; background: var(--raised); font-weight: 700; border-radius: 4px; white-space: nowrap; }
.btn:hover { background: #3A3A3A; }
.btn.on, .btn[aria-pressed="true"] { background: var(--accent); color: #000000; }
.btn.on:hover { background: #FFB13D; }
h2 { margin-bottom: .8rem; font-size: 1.15rem; }
.side { display: grid; gap: .8rem; align-content: start; }
.side .card { display: grid; grid-template-columns: 10rem minmax(0, 1fr); gap: .8rem; }
.side .thumb { align-self: start; }
.side .info { padding: 0; }
.side .thumb > svg { width: 2rem; height: 2rem; margin: -1rem 0 0 -1rem; }

.form { display: grid; grid-template-columns: 2fr 3fr 1.2fr 1fr auto auto; gap: .8rem; align-items: end; padding: 1rem; margin-bottom: 1.4rem; background: var(--surface); }
label { display: grid; gap: .3rem; color: var(--muted); font-size: .9rem; }
label input, label select { width: 100%; height: 2.6rem; padding: 0 .7rem; background: #0D0D0D; color: var(--text); border: 1px solid #3A3A3A; border-radius: 4px; font-size: 1rem; }
label input[readonly] { color: var(--muted); }
.form .btn { height: 2.6rem; }
.row { display: grid; grid-template-columns: 7rem minmax(0, 1fr) 8rem 5rem 11rem 14rem; gap: 1rem; align-items: center; padding: .5rem 0; border-bottom: 1px solid var(--surface); }
.row > span { color: var(--muted); }
.row > .name { color: var(--text); font-weight: 700; overflow-wrap: anywhere; }

footer { padding: 1.4rem 0; background: var(--surface); color: var(--muted); text-align: center; }
dialog { width: 28rem; padding: 1.6rem; background: var(--surface); color: var(--text); border: 0; border-top: 3px solid var(--accent); border-radius: 4px; }
dialog::backdrop { background: rgba(0, 0, 0, .75); }
dialog label { margin-bottom: 1.1rem; }
dialog .check { display: flex; align-items: center; gap: .7rem; color: var(--text); font-size: 1rem; }
dialog .check input { width: 1.2rem; height: 1.2rem; accent-color: var(--accent); }
#toast { position: fixed; left: 50%; bottom: 2rem; z-index: 20; padding: .8rem 1.4rem; background: var(--accent); color: #000000; font-weight: 700; border-radius: 4px; opacity: 0; transform: translate(-50%, 1rem); transition: opacity .2s, transform .2s; pointer-events: none; }
#toast.show { opacity: 1; transform: translate(-50%, 0); }

#intro { position: fixed; top: 0; right: 0; bottom: 0; left: 0; z-index: 30; display: grid; place-items: center; overflow: hidden; background: #000000; cursor: pointer; animation: leave .35s 2.15s ease-in forwards; }
#intro > * { grid-area: 1 / 1; }
#kernel { width: 14vh; height: 14vh; animation: wiggle .9s linear forwards; }
#flash { width: 60vh; height: 60vh; border-radius: 50%; background: radial-gradient(circle, #FFFFFF 0%, #FFD27A 25%, rgba(255, 153, 0, 0) 70%); opacity: 0; animation: flash .4s .88s ease-out; }
.bit { width: 9vh; height: 9vh; opacity: 0; animation: fly 1.5s .9s cubic-bezier(.12, .7, .4, 1) forwards; }
#slam { animation: slam .32s 1.25s cubic-bezier(.5, 0, .9, .4) both; }
#slam .logo { font-size: 19vh; animation: impact .4s 1.57s ease-out; }
#skip { align-self: end; margin-bottom: 4vh; color: #7D7D7D; }
@keyframes wiggle {
    0%, 20% { transform: rotate(0); }
    30% { transform: rotate(-10deg); }
    40% { transform: rotate(11deg) scale(1.04); }
    50% { transform: rotate(-15deg) scale(1.08); }
    60% { transform: rotate(17deg) scale(1.12); }
    70% { transform: rotate(-21deg) scale(1.18); }
    80% { transform: rotate(23deg) scale(1.25); }
    90% { transform: rotate(-26deg) scale(1.35); opacity: 1; }
    99% { transform: rotate(8deg) scale(1.7); opacity: 1; }
    100% { transform: scale(2); opacity: 0; }
}
@keyframes flash { 0% { opacity: 1; transform: scale(.2); } 100% { opacity: 0; transform: scale(3); } }
@keyframes fly {
    0% { opacity: 1; transform: translate(0, 0) scale(.2); }
    55% { opacity: 1; transform: translate(var(--x), var(--y)) rotate(var(--r)) scale(var(--s)); }
    100% { opacity: 1; transform: translate(calc(var(--x) * 1.15), calc(var(--y) + 45vh)) rotate(calc(var(--r) * 1.6)) scale(var(--s)); }
}
@keyframes slam { 0% { opacity: 0; transform: scale(9); } 40% { opacity: 1; } 100% { opacity: 1; transform: scale(1); } }
@keyframes impact { 0% { transform: scale(.9); } 25% { transform: scale(1.05) translate(.6vh, -.5vh); } 50% { transform: scale(.98) translate(-.5vh, .4vh); } 75% { transform: scale(1.01) translate(.2vh, 0); } 100% { transform: none; } }
@keyframes leave { to { opacity: 0; } }
]==]
