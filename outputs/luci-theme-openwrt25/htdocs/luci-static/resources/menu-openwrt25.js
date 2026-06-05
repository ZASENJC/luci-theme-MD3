'use strict';
'require baseclass';
'require ui';

return baseclass.extend({
	__init__() {
		ui.menu.load().then(tree => this.render(tree));
	},

	render(tree) {
		let node = tree;
		let url = '';

		this.renderModeMenu(node);

		if (L.env.dispatchpath.length >= 3) {
			for (let i = 0; i < 3 && node; i++) {
				node = node.children[L.env.dispatchpath[i]];
				url += (url ? '/' : '') + L.env.dispatchpath[i];
			}

			if (node)
				this.renderTabMenu(node, url);
		}

		const toggle = document.querySelector('#menubar > .navigation');
		if (toggle)
			toggle.addEventListener('click', ui.createHandlerFn(this, 'handleSidebarToggle'));
	},

	handleMenuExpand(ev) {
		const link = ev.target;
		const submenu = link.nextElementSibling;

		document.querySelectorAll('ul.mainmenu.l1 > li.active').forEach(li => {
			if (li !== link.parentNode)
				li.classList.remove('active');
		});

		if (!submenu)
			return;

		link.parentNode.classList.toggle('active');
		link.blur();
		ev.preventDefault();
		ev.stopPropagation();
	},

	renderMainMenu(tree, url, level) {
		const l = (level || 0) + 1;
		const ul = E('ul', { 'class': 'mainmenu l%d'.format(l) });
		const children = ui.menu.getChildren(tree);

		if (children.length === 0 || l > 2)
			return E([]);

		children.forEach(child => {
			const selected = L.env.dispatchpath[l] === child.name;
			const className = 'mainmenu-item-%s%s'.format(child.name, selected ? ' selected' : '');

			ul.appendChild(E('li', { 'class': className }, [
				E('a', {
					'href': L.url(url, child.name),
					'click': l === 1 ? ui.createHandlerFn(this, 'handleMenuExpand') : ''
				}, [ _(child.title) ]),
				this.renderMainMenu(child, url + '/' + child.name, l)
			]));
		});

		if (l === 1) {
			const main = document.querySelector('#mainmenu');
			if (main)
				main.appendChild(E('div', [ ul ]));
		}

		return ul;
	},

	renderModeMenu(tree) {
		const menu = document.querySelector('#modemenu');
		const children = ui.menu.getChildren(tree);

		if (!menu)
			return;

		children.forEach((child, index) => {
			const active = L.env.requestpath.length ? child.name === L.env.requestpath[0] : index === 0;

			menu.appendChild(E('div', { 'class': active ? 'active' : '' }, [
				E('a', { 'href': L.url(child.name) }, [ _(child.title) ])
			]));

			if (active)
				this.renderMainMenu(child, child.name);
		});

		if (menu.children.length > 1)
			menu.style.display = '';
	},

	renderTabMenu(tree, url, level) {
		const container = document.querySelector('#tabmenu');
		const l = (level || 0) + 1;
		const ul = E('ul', { 'class': 'cbi-tabmenu' });
		const children = ui.menu.getChildren(tree);
		let activeNode = null;

		if (!container || children.length === 0)
			return E([]);

		children.forEach(child => {
			const active = L.env.dispatchpath[l + 2] === child.name;
			const className = 'tabmenu-item-%s%s'.format(child.name, active ? ' cbi-tab' : '');

			ul.appendChild(E('li', { 'class': className }, [
				E('a', { 'href': L.url(url, child.name) }, [ _(child.title) ])
			]));

			if (active)
				activeNode = child;
		});

		container.appendChild(ul);
		container.style.display = '';

		if (activeNode)
			container.appendChild(this.renderTabMenu(activeNode, url + '/' + activeNode.name, l));

		return ul;
	},

	handleSidebarToggle(ev) {
		const btn = ev.currentTarget;
		const bar = document.querySelector('#mainmenu');

		btn.classList.toggle('active');
		if (bar)
			bar.classList.toggle('active');
	}
});
