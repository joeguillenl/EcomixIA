(function () {
    'use strict';

    const form = document.getElementById('account-token-form');
    const code = form.elements.namedItem('Code');
    const userId = form.elements.namedItem('UserId');
    const url = new URL(window.location.href);
    const fragment = new URLSearchParams(url.hash.slice(1));
    const fragmentCodes = fragment.getAll('code');
    const fragmentUsers = fragment.getAll('userId');

    if (!code.value && fragmentCodes.length === 1 && (!userId || fragmentUsers.length === 1)) {
        code.value = fragmentCodes[0];
        if (userId) {
            userId.value = fragmentUsers[0];
        }
    }

    const ready = Boolean(code.value.trim() && (!userId || userId.value.trim()));
    form.querySelector('button[type="submit"]').disabled = !ready;
    document.getElementById('account-token-error').hidden = ready;

    if (fragment.has('code') || fragment.has('userId') || url.searchParams.has('code') || url.searchParams.has('userId')) {
        url.hash = '';
        url.searchParams.delete('code');
        url.searchParams.delete('userId');
        window.history.replaceState(null, '', url);
    }
}());
