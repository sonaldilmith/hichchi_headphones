let youtubeReady = false;
let youtubePlayer = null;
let pendingYoutubePayload = null;
let currentVolume = 30;
let paused = false;
let autoNext = true;
let loopPlaylist = true;
let hasPlaylist = false;

window.onYouTubeIframeAPIReady = function () {
    youtubeReady = true;

    if (pendingYoutubePayload) {
        const payload = pendingYoutubePayload;
        pendingYoutubePayload = null;
        playYoutube(payload);
    }
};

function postToClient(eventName, data = {}) {
    const resource = typeof GetParentResourceName === 'function' ? GetParentResourceName() : 'hichchi_headphones';

    fetch(`https://${resource}/${eventName}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify(data)
    }).catch(() => {});
}

function ensurePlayerHolder() {
    let holder = document.getElementById('youtube-player');

    if (!holder) {
        holder = document.createElement('div');
        holder.id = 'youtube-player';
        document.body.appendChild(holder);
    }

    return holder;
}

function destroyYoutubePlayer() {
    if (youtubePlayer && typeof youtubePlayer.destroy === 'function') {
        try {
            youtubePlayer.destroy();
        } catch (e) {}
    }

    youtubePlayer = null;
    paused = false;
    const holder = ensurePlayerHolder();
    holder.innerHTML = '';
}

function safePlay() {
    if (!youtubePlayer || typeof youtubePlayer.playVideo !== 'function') return;

    try {
        youtubePlayer.playVideo();
    } catch (e) {}
}

function safeSetVolume(volume) {
    currentVolume = Math.max(0, Math.min(100, Number(volume) || 30));

    if (!youtubePlayer || typeof youtubePlayer.setVolume !== 'function') return;

    try {
        youtubePlayer.setVolume(currentVolume);
    } catch (e) {}
}

function playYoutube(payload) {
    if (!youtubeReady || typeof YT === 'undefined' || typeof YT.Player !== 'function') {
        pendingYoutubePayload = payload;
        postToClient('youtubeStatus', { ready: false });
        return;
    }

    destroyYoutubePlayer();
    ensurePlayerHolder();

    currentVolume = Math.max(0, Math.min(100, Number(payload.volume) || 30));
    autoNext = payload.autoNext !== false;
    loopPlaylist = payload.loopPlaylist !== false;
    hasPlaylist = Boolean(payload.list);

    const playerVars = {
        autoplay: 1,
        controls: 0,
        disablekb: 1,
        fs: 0,
        iv_load_policy: 3,
        modestbranding: 1,
        playsinline: 1,
        rel: 0,
        enablejsapi: 1
    };

    if (payload.list && payload.videoId && payload.mixMode) {
        playerVars.list = payload.list;
        playerVars.loop = loopPlaylist ? 1 : 0;
    }

    youtubePlayer = new YT.Player('youtube-player', {
        width: '300',
        height: '200',
        videoId: payload.videoId || undefined,
        playerVars,
        events: {
            onReady: function (event) {
                safeSetVolume(currentVolume);

                try {
                    if (payload.list && !payload.mixMode) {
                        event.target.loadPlaylist({
                            listType: 'playlist',
                            list: payload.list,
                            index: Number(payload.index) || 0,
                            startSeconds: 0,
                            suggestedQuality: 'small'
                        });
                    } else if (payload.videoId) {
                        event.target.loadVideoById(payload.videoId);
                    }
                } catch (e) {}

                setTimeout(safePlay, 300);
                postToClient('youtubeStatus', { ready: true, playing: true, playlist: hasPlaylist });
            },
            onStateChange: function (event) {
                if (event.data === YT.PlayerState.PLAYING) {
                    paused = false;
                    postToClient('youtubeStatus', { playing: true, paused: false, playlist: hasPlaylist });
                    return;
                }

                if (event.data === YT.PlayerState.PAUSED) {
                    paused = true;
                    postToClient('youtubeStatus', { playing: true, paused: true, playlist: hasPlaylist });
                    return;
                }

                if (event.data === YT.PlayerState.ENDED) {
                    if (hasPlaylist && autoNext) {
                        setTimeout(function () {
                            try {
                                youtubePlayer.nextVideo();
                                youtubePlayer.playVideo();
                            } catch (e) {
                                if (loopPlaylist) {
                                    try {
                                        youtubePlayer.playVideoAt(0);
                                    } catch (e2) {}
                                }
                            }
                        }, 300);
                    } else if (loopPlaylist && payload.videoId) {
                        setTimeout(function () {
                            try {
                                youtubePlayer.seekTo(0);
                                youtubePlayer.playVideo();
                            } catch (e) {}
                        }, 300);
                    }
                }
            },
            onError: function (event) {
                postToClient('youtubeError', { code: event.data || 0 });
            }
        }
    });
}

window.addEventListener('message', function (event) {
    const data = event.data || {};

    if (data.action === 'playYoutube') {
        playYoutube(data);
        return;
    }

    if (data.action === 'stopYoutube') {
        destroyYoutubePlayer();
        return;
    }

    if (data.action === 'pauseYoutube') {
        if (youtubePlayer && typeof youtubePlayer.pauseVideo === 'function') {
            try {
                youtubePlayer.pauseVideo();
                paused = true;
            } catch (e) {}
        }
        return;
    }

    if (data.action === 'resumeYoutube') {
        if (youtubePlayer && typeof youtubePlayer.playVideo === 'function') {
            try {
                youtubePlayer.playVideo();
                paused = false;
            } catch (e) {}
        }
        return;
    }

    if (data.action === 'toggleYoutube') {
        if (!youtubePlayer) return;

        if (paused) {
            try {
                youtubePlayer.playVideo();
                paused = false;
            } catch (e) {}
        } else {
            try {
                youtubePlayer.pauseVideo();
                paused = true;
            } catch (e) {}
        }
        return;
    }

    if (data.action === 'setVolume') {
        safeSetVolume((Number(data.volume) || 0.3) * 100);
    }
});
