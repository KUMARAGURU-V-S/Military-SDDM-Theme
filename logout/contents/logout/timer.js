/*
 *  National Investigation Agency (NIA) - Tactical Logout Timer Library
 */
.pragma library

var callbacks = [];

function addCancelAutoTriggerCallback(callback) {
    callbacks.push(callback);
}

function cancelAutoTrigger() {
    callbacks.forEach(function(c) {
        if (!c) return;
        try { c(); } catch(e) {}
    });
}
