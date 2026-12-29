CornHub.JS = [==[
var CH = (function () {
    'use strict';

    var SVG = 'http://www.w3.org/2000/svg';
    var SORTS = ['new', 'popular', 'top'];
    var config = { text: {}, cats: [], langs: [], lang: 'en', player: '', intro: true };
    var videos = [], incoming = [], loaded = false, admin = false;
    var page = 'home', cat = '', sort = 'new', current = '', editing = '', formCat = '';
    var introTimers = [], toastTimer = 0, previewTimer = 0, joke = 0;

    function $(id) { return document.getElementById(id); }

    function t(key) { return config.text[key] || key; }

    function send(name) {
        if (window.cornhub && window.cornhub[name]) {
            window.cornhub[name].apply(null, Array.prototype.slice.call(arguments, 1));
        }
    }

    function el(tag, attrs, kids) {
        var node = document.createElement(tag);
        Object.keys(attrs || {}).forEach(function (key) {
            if (key === 'text') node.textContent = attrs[key];
            else if (key === 'click') node.addEventListener('click', attrs[key]);
            else if (attrs[key] !== null) node.setAttribute(key, attrs[key]);
        });
        (kids || []).forEach(function (kid) { node.appendChild(kid); });
        return node;
    }

    function icon(name) {
        var svg = document.createElementNS(SVG, 'svg');
        var use = document.createElementNS(SVG, 'use');
        svg.setAttribute('aria-hidden', 'true');
        use.setAttribute('href', '#i-' + name);
        svg.appendChild(use);
        return svg;
    }

    function fill(id, nodes) {
        var box = $(id);
        box.textContent = '';
        nodes.forEach(function (node) { box.appendChild(node); });
    }

    function number(value) {
        try { return value.toLocaleString(config.lang); } catch (error) { return String(value); }
    }

    function clock(seconds) {
        var h = Math.floor(seconds / 3600), m = Math.floor(seconds / 60) % 60, s = seconds % 60;
        return (h ? h + ':' + (m < 10 ? '0' : '') : '') + m + ':' + (s < 10 ? '0' : '') + s;
    }

    function seconds(text) {
        if (!/^\d{1,5}(:[0-5]?\d){0,2}$/.test(text)) return 0;
        return text.split(':').reduce(function (sum, part) { return sum * 60 + Number(part); }, 0);
    }

    function rating(video) {
        var total = video.likes + video.dislikes;
        return total ? Math.round(100 * video.likes / total) : -1;
    }

    function percent(video) {
        var value = rating(video);
        return value < 0 ? '–' : value + '%';
    }

    function clean(video) {
        ['duration', 'added', 'views', 'likes', 'dislikes', 'vote', 'fav'].forEach(function (key) {
            video[key] = Number(video[key]) || 0;
        });
        return video;
    }

    function find(id) {
        return videos.filter(function (video) { return video.id === id; })[0];
    }

    function stat(name, value, label, extra) {
        return el('span', { 'class': 'stat ' + (extra || ''), title: label }, [icon(name), el('span', { text: value })]);
    }

    function thumb(video) {
        var base = 'https://i.ytimg.com/vi/' + video.id + '/mq';
        var image = el('img', { src: base + 'default.jpg', alt: '', loading: 'lazy' });
        var node = el('span', { 'class': 'thumb' }, [icon('bag'), image, el('span', { 'class': 'time', text: clock(video.duration) })]);
        var frame = 0;
        image.addEventListener('error', function () {
            if (frame) node.stop();
            else image.hidden = true;
        });
        node.start = function () {
            clearInterval(previewTimer);
            previewTimer = setInterval(function () {
                if (!image.isConnected || image.hidden) {
                    clearInterval(previewTimer);
                    return;
                }
                frame = frame % 3 + 1;
                image.src = base + frame + '.jpg';
            }, 600);
        };
        node.stop = function () {
            clearInterval(previewTimer);
            frame = 0;
            image.src = base + 'default.jpg';
        };
        return node;
    }

    function markHeart(node, video) {
        var label = t(video.fav ? 'fav_remove' : 'fav_add');
        node.setAttribute('aria-pressed', String(video.fav === 1));
        node.setAttribute('aria-label', label);
        node.title = label;
    }

    function card(video, index) {
        var image = thumb(video);
        var heart = el('button', { 'class': 'heart', click: function () {
            send('fav', video.id, video.fav ? 0 : 1);
        } }, [icon('heart')]);
        var stats = [stat('eye', number(video.views), t('views'))];
        if (!cat) stats.push(el('span', { text: t('cat_' + video.cat) }));
        if (rating(video) >= 0) stats.push(stat('up', percent(video), t('rating'), 'good'));
        markHeart(heart, video);
        var node = el('div', { 'class': 'card', 'data-id': video.id, style: '--i: ' + Math.min(index, 15) }, [
            image,
            el('button', { 'class': 'open', text: video.title, click: function () { watch(video.id); } }),
            el('span', { 'class': 'meta' }, stats),
            heart
        ]);
        node.addEventListener('mouseenter', image.start);
        node.addEventListener('mouseleave', image.stop);
        return node;
    }

    function ghost() {
        return el('div', { 'class': 'card ghost', 'aria-hidden': 'true' }, [el('span', { 'class': 'thumb' }), el('i'), el('i')]);
    }

    function listed() {
        var query = $('query').value.trim().toLocaleLowerCase();
        return videos.filter(function (video) {
            if (page === 'favorites' && !video.fav) return false;
            if (cat && video.cat !== cat) return false;
            return !query || (video.title + ' ' + t('cat_' + video.cat)).toLocaleLowerCase().indexOf(query) >= 0;
        }).sort(function (a, b) {
            if (sort === 'popular') return b.views - a.views;
            if (sort === 'top') return rating(b) - rating(a) || b.likes - a.likes;
            return b.added - a.added;
        });
    }

    function renderNav() {
        function item(key, target, category, count, extra) {
            var active = page === target && cat === category;
            var node = el('button', { text: t(key), 'class': extra || null, 'aria-current': active ? 'page' : null, click: function () {
                $('query').value = '';
                go(target, category);
            } });
            if (count) node.appendChild(el('small', { text: number(count) }));
            return node;
        }
        function total(key, value) {
            return videos.filter(function (video) { return video[key] === value; }).length;
        }
        var items = [item('home', 'home', '')];
        config.cats.forEach(function (name) { items.push(item('cat_' + name, 'home', name, total('cat', name))); });
        items.push(item('favorites', 'favorites', '', total('fav', 1), 'push'));
        if (admin) items.push(item('admin', 'admin', ''));
        fill('nav', items);
    }

    function renderList() {
        var list = listed(), query = $('query').value.trim(), line = (config.text.jokes || [''])[joke];
        var title = query ? '"' + query + '"' : page === 'favorites' ? t('favorites') : cat ? t('cat_' + cat) : '';
        $('heading').textContent = !loaded ? t('loading') : title || line;
        $('joke').textContent = loaded && title ? line : '';
        $('sort').setAttribute('aria-label', t('sort'));
        fill('sort', SORTS.map(function (name) {
            return el('button', { text: t('sort_' + name), 'aria-pressed': String(sort === name), click: function () {
                sort = name;
                renderList();
                $('sort').children[SORTS.indexOf(name)].focus();
            } });
        }));
        fill('grid', loaded ? list.map(card) : Array.apply(null, Array(12)).map(ghost));
        $('grid').setAttribute('aria-busy', String(!loaded));
        $('empty').hidden = !loaded || list.length > 0;
        $('empty-icon').setAttribute('href', page === 'favorites' && !query ? '#i-bag' : '#i-kernel');
        $('empty-text').textContent = page === 'favorites' && !query ? t('none_fav') : t('none');
    }

    function renderPanel(video) {
        var score = rating(video);
        var focused = Array.prototype.indexOf.call($('panel').querySelectorAll('button'), document.activeElement);
        var share = el('span');
        share.style.width = Math.max(score, 0) + '%';
        $('watch-title').textContent = video.title;
        function vote(name, value, count) {
            return el('button', { 'class': 'btn', title: t(name), 'aria-label': t(name) + ': ' + count, 'aria-pressed': String(video.vote === value), click: function () {
                if (value > 0 && video.vote !== value) burst(this);
                send('vote', video.id, video.vote === value ? 0 : value);
            } }, [icon(value > 0 ? 'up' : 'down'), el('span', { text: number(count) })]);
        }
        fill('panel', [
            el('button', { 'class': 'btn', text: t('cat_' + video.cat), click: function () { go('home', video.cat); } }),
            el('span', { 'class': 'count', text: t('views') + ': ' + number(video.views) }),
            el('button', { 'class': 'btn', 'aria-pressed': String(video.fav === 1), click: function () {
                send('fav', video.id, video.fav ? 0 : 1);
            } }, [icon('heart'), el('span', { text: t(video.fav ? 'fav_remove' : 'fav_add') })]),
            el('div', { 'class': 'votes' }, [vote('like', 1, video.likes), vote('dislike', -1, video.dislikes)]),
            el('div', { 'class': 'score', text: t('rating') + ': ' }, [el('b', { text: percent(video) }), el('i', {}, [share])])
        ]);
        if (focused >= 0) $('panel').querySelectorAll('button')[focused].focus();
    }

    function renderRelated(video) {
        fill('related', videos.filter(function (other) {
            return other.id !== video.id;
        }).sort(function (a, b) {
            return (b.cat === video.cat) - (a.cat === video.cat) || b.views - a.views;
        }).slice(0, 8).map(card));
    }

    function renderAdmin() {
        formCat = formCat || config.cats[0];
        fill('f-cat', config.cats.map(function (name) {
            var input = el('input', { type: 'radio', name: 'cat', value: name });
            input.checked = name === formCat;
            input.addEventListener('change', function () { formCat = name; });
            return el('label', {}, [input, el('span', { 'class': 'btn', text: t('cat_' + name) })]);
        }));
        $('f-save').textContent = t(editing ? 'save' : 'add');
        $('f-link').readOnly = !!editing;
        $('f-cancel').hidden = !editing;
        fill('rows', videos.map(function (video) {
            var remove = el('button', { 'class': 'btn', text: t('delete'), click: function () {
                if (remove.classList.contains('on')) {
                    send('admin', 3, video.id, '', '', 0);
                    return;
                }
                remove.classList.add('on');
                remove.textContent = t('confirm');
                setTimeout(function () {
                    remove.classList.remove('on');
                    remove.textContent = t('delete');
                }, 3000);
            } });
            return el('div', { 'class': 'row' }, [
                thumb(video),
                el('span', { 'class': 'name', text: video.title }),
                el('span', { text: t('cat_' + video.cat) }),
                el('span', { text: clock(video.duration) }),
                el('button', { 'class': 'btn', text: t('edit'), click: function () { edit(video); } }),
                remove
            ]);
        }));
    }

    function edit(video) {
        editing = video ? video.id : '';
        $('f-link').value = editing;
        $('f-title').value = video ? video.title : '';
        $('f-dur').value = video ? clock(video.duration) : '';
        if (video) formCat = video.cat;
        renderAdmin();
        if (video) {
            $('f-title').focus();
            window.scrollTo(0, 0);
        }
    }

    function render() {
        var video = page === 'watch' && find(current);
        if ((page === 'watch' && !video) || (page === 'admin' && !admin)) page = 'home';
        if (page !== 'watch') $('screen').textContent = '';
        $('page-list').hidden = page !== 'home' && page !== 'favorites';
        $('page-watch').hidden = page !== 'watch';
        $('page-admin').hidden = page !== 'admin';
        renderNav();
        if (page === 'watch') {
            renderPanel(video);
            renderRelated(video);
        } else if (page === 'admin') {
            renderAdmin();
        } else {
            renderList();
        }
    }

    function go(target, category) {
        page = target;
        cat = category || '';
        joke = Math.floor(Math.random() * (config.text.jokes || ['']).length);
        window.scrollTo(0, 0);
        render();
        $('grid').classList.remove('fresh');
        void $('grid').offsetWidth;
        $('grid').classList.add('fresh');
    }

    function watch(id) {
        current = id;
        go('watch');
        fill('screen', [el('iframe', {
            src: config.player + '?v=' + encodeURIComponent(id),
            title: find(id).title,
            allow: 'autoplay; encrypted-media; fullscreen; picture-in-picture',
            allowfullscreen: ''
        })]);
        $('watch-title').focus();
        send('view', id);
    }

    function scatter(count, reach, out, place) {
        for (var i = 0; i < count; i++) {
            var bit = icon('pop');
            var angle = Math.PI * 2 * (i + Math.random()) / count, distance = reach * Math.sqrt(0.08 + Math.random() * 0.92);
            bit.setAttribute('class', 'bit');
            bit.style.setProperty('--x', Math.cos(angle) * distance * 1.2 + 'vh');
            bit.style.setProperty('--y', Math.sin(angle) * distance * 0.8 - reach / 6 + 'vh');
            bit.style.setProperty('--r', Math.random() * 900 - 450 + 'deg');
            bit.style.setProperty('--s', 0.4 + Math.random() * 1.6);
            bit.style.setProperty('--out', out);
            place(bit);
        }
    }

    function burst(node) {
        var box = node.getBoundingClientRect();
        scatter(12, 18, 1.2, function (bit) {
            bit.classList.add('burst');
            bit.style.left = box.left + box.width / 2 + 'px';
            bit.style.top = box.top + box.height / 2 + 'px';
            document.body.appendChild(bit);
            setTimeout(function () { bit.remove(); }, 900);
        });
    }

    function endIntro() {
        introTimers.forEach(clearTimeout);
        introTimers = [];
        $('intro').hidden = true;
        $('intro').querySelectorAll('.bit').forEach(function (bit) { bit.remove(); });
    }

    function playIntro() {
        endIntro();
        scatter(40, 75, 3.5, function (bit) { $('intro').insertBefore(bit, $('slam')); });
        $('intro').hidden = false;
        introTimers = [setTimeout(function () { send('pop'); }, 880), setTimeout(endIntro, 2500)];
    }

    function toast(text) {
        $('toast').textContent = text;
        $('toast').classList.add('show');
        clearTimeout(toastTimer);
        toastTimer = setTimeout(function () { $('toast').classList.remove('show'); }, 2600);
    }

    function setup(data) {
        config = data;
        document.documentElement.lang = config.lang;
        document.querySelectorAll('[data-text]').forEach(function (node) { node.textContent = t(node.dataset.text); });
        document.querySelectorAll('[data-hint]').forEach(function (node) {
            node.placeholder = t(node.dataset.hint);
            node.setAttribute('aria-label', t(node.dataset.hint));
        });
        document.querySelectorAll('[data-tip]').forEach(function (node) {
            node.title = t(node.dataset.tip);
            node.setAttribute('aria-label', t(node.dataset.tip));
        });
        fill('language', [{ code: 'auto', name: t('auto') }].concat(config.langs).map(function (lang) {
            return el('button', { 'class': 'btn', text: lang.name, 'aria-pressed': String(lang.code === config.choice), click: function () { send('lang', lang.code); } });
        }));
        if ($('settings').open) $('language').querySelector('[aria-pressed="true"]').focus();
        $('intro-on').checked = config.intro;
        render();
    }

    $('home').addEventListener('click', function () {
        $('query').value = '';
        go('home');
    });
    $('close').addEventListener('click', function () { send('close'); });
    $('search').addEventListener('submit', function (event) {
        event.preventDefault();
        go('home');
    });
    $('query').addEventListener('input', function () {
        if (page === 'home' && !cat) renderList();
        else go('home');
    });
    $('settings-open').addEventListener('click', function () { $('settings').showModal(); });
    $('settings-close').addEventListener('click', function () { $('settings').close(); });
    $('intro-on').addEventListener('change', function () { send('intro', this.checked); });
    $('f-cancel').addEventListener('click', function () { edit(null); });
    $('form').addEventListener('submit', function (event) {
        event.preventDefault();
        var duration = seconds($('f-dur').value.trim());
        if (!duration) {
            toast(t('n_invalid'));
            return;
        }
        send('admin', editing ? 2 : 1, $('f-link').value.trim(), $('f-title').value.trim(), formCat, duration);
    });
    $('intro').addEventListener('click', endIntro);
    document.addEventListener('keydown', function (event) {
        if (!$('intro').hidden) {
            event.preventDefault();
            endIntro();
        }
    });

    return {
        setup: setup,
        open: function () {
            $('query').value = '';
            go('home');
            if (config.intro) playIntro();
        },
        close: function () {
            endIntro();
            if ($('settings').open) $('settings').close();
            $('screen').textContent = '';
        },
        state: function (rows, first, last, isAdmin) {
            if (first) incoming = [];
            incoming = incoming.concat(Array.isArray(rows) ? rows.map(clean) : []);
            if (!last) return;
            videos = incoming;
            loaded = true;
            admin = isAdmin;
            if (editing && !find(editing)) edit(null);
            render();
        },
        update: function (row) {
            var video = find(row.id);
            if (!video) return;
            Object.assign(video, clean(row));
            renderNav();
            if (page === 'watch' && current === row.id) renderPanel(video);
            if (page === 'favorites') renderList();
            document.querySelectorAll('.card[data-id="' + video.id + '"] .heart').forEach(function (node) { markHeart(node, video); });
        },
        notice: function (key) {
            if (key === 'saved') edit(null);
            toast(t('n_' + key));
        }
    };
})();
]==]
