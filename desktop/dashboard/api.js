// Network layer: command execution, catalog/target discovery, output and history.

function isResponseError(response) {
    return response.ok === false || (typeof response.status === 'number' && (response.status < 200 || response.status >= 300));
}

function formatHttpStatus(response) {
    const status = typeof response.status === 'number' ? response.status : null;
    const statusText = typeof response.statusText === 'string' ? response.statusText.trim() : '';
    if (status !== null && statusText) return `HTTP ${status} ${statusText}`;
    if (status !== null) return `HTTP ${status}`;
    return statusText || 'HTTP error';
}

async function readErrorBody(response) {
    if (typeof response.text === 'function') {
        try {
            const text = await response.text();
            const trimmed = typeof text === 'string' ? text.trim() : '';
            if (!trimmed) return { json: null, text: '' };
            try {
                const parsed = JSON.parse(trimmed);
                if (parsed && typeof parsed === 'object' && !Array.isArray(parsed)) {
                    return { json: parsed, text: trimmed };
                }
            } catch {
                // Non-JSON error body (HTML, plain text, etc.)
            }
            return { json: null, text: trimmed };
        } catch {
            return { json: null, text: '' };
        }
    }
    if (typeof response.json === 'function') {
        try {
            const parsed = await response.json();
            if (parsed && typeof parsed === 'object' && !Array.isArray(parsed)) {
                return { json: parsed, text: '' };
            }
        } catch {
            // Ignore malformed JSON on error responses
        }
    }
    return { json: null, text: '' };
}

async function extractHttpError(response) {
    const { json, text } = await readErrorBody(response);
    const statusCode = typeof response.status === 'number' ? `HTTP_${response.status}` : 'HTTP_ERROR';
    if (json?.error && typeof json.error === 'object') {
        return {
            code: typeof json.error.code === 'string' && json.error.code ? json.error.code : statusCode,
            message: typeof json.error.message === 'string' && json.error.message
                ? json.error.message
                : formatHttpStatus(response),
        };
    }
    let detail = '';
    if (typeof json?.detail === 'string') {
        detail = json.detail.trim();
    } else if (Array.isArray(json?.detail)) {
        detail = json.detail
            .map(item => (item && typeof item.msg === 'string' ? item.msg.trim() : ''))
            .filter(Boolean)
            .join('; ');
    } else if (typeof json?.message === 'string') {
        detail = json.message.trim();
    }
    if (detail) {
        return { code: statusCode, message: detail };
    }
    if (text) {
        const snippet = text.length > 300 ? `${text.slice(0, 300)}…` : text;
        const prefix = typeof response.status === 'number' ? `HTTP ${response.status}: ` : '';
        return { code: statusCode, message: `${prefix}${snippet}` };
    }
    return { code: statusCode, message: formatHttpStatus(response) };
}

function getSessionToken() {
    if (typeof document === 'undefined' || typeof document.querySelector !== 'function') {
        return '';
    }
    const meta = document.querySelector('meta[name="mechanic-token"]');
    const content = meta && typeof meta.getAttribute === 'function' ? meta.getAttribute('content') : '';
    return typeof content === 'string' ? content.trim() : '';
}

function buildJsonHeaders() {
    const headers = { 'Content-Type': 'application/json' };
    const token = getSessionToken();
    if (token) {
        headers['X-Mechanic-Token'] = token;
    }
    return headers;
}

async function postExecute(command, input = {}) {
    const response = await fetch('/api/execute', {
        method: 'POST',
        headers: buildJsonHeaders(),
        body: JSON.stringify({ command, input })
    });
    if (isResponseError(response)) {
        return { success: false, error: await extractHttpError(response) };
    }
    return response.json();
}

function addToHistory(cmd, result) {
    if (!commandHistory[cmd]) commandHistory[cmd] = [];
    const entries = commandHistory[cmd];
    entries.push({
        result,
        timestamp: new Date().toISOString()
    });
    if (entries.length > MAX_HISTORY_PER_COMMAND) entries.splice(0, entries.length - MAX_HISTORY_PER_COMMAND);
    historyIndex[cmd] = entries.length - 1;
}

async function executeCommand(command, input = {}) {
    try {
        const result = await postExecute(command, input);

        addToHistory(command, result);
        consoleOutput.textContent = JSON.stringify(result, null, 2);

        // Update view if we're looking at this command
        if (currentCommand === command) {
            displayCurrentResult();
        }

        return result;
    } catch (err) {
        consoleOutput.textContent = `Error: ${err.message}`;
        return { success: false, error: { code: 'NETWORK_ERROR', message: err.message } };
    }
}

async function loadCommandCatalog() {
    try {
        const result = await postExecute('commands.list', {});
        const commands = result && result.success && Array.isArray(result.data?.commands)
            ? result.data.commands
            : null;
        if (!commands) throw new Error(result?.error?.message || 'Catalog response was invalid');
        installCommandCatalog(commands);
    } catch (error) {
        commandCatalog = new Map();
        commandPicker.replaceChildren();
        const option = document.createElement('option');
        option.value = '';
        option.textContent = 'Catalog unavailable';
        commandPicker.appendChild(option);
        catalogStatus.textContent = 'Use the raw command console below.';
        renderSidebar();
    }
}

async function loadDiagnosticTargets() {
    try {
        const result = await postExecute('diagnostic.targets', {});
        if (!result?.success || !Array.isArray(result.data?.targets)) throw new Error('Target response was invalid');
        installDiagnosticTargets(result.data.targets);
    } catch (error) {
        diagnosticTargets = [];
        selectedDiagnosticTarget = null;
        targetStatus.textContent = 'Target discovery unavailable';
    }
}

// Version and port are optional: older servers only return { status }.
async function loadServerInfo() {
    let info = null;
    try {
        const response = await fetch('/health');
        if (isResponseError(response)) throw new Error(formatHttpStatus(response));
        info = await response.json();
    } catch (error) {
        info = null;
    }
    renderServerInfo(info);
}

// Fetch and render addon output for the selected target. Responses for a target
// that is no longer selected are ignored.
async function fetchAddonOutput() {
    if (!selectedDiagnosticTarget) {
        clearOutputPane('Select a diagnostic target to load addon output.');
        targetStatus.textContent = diagnosticTargets.length ? 'Choose a target to read diagnostics' : targetStatus.textContent;
        return;
    }
    const requestedTarget = { ...selectedDiagnosticTarget };
    try {
        const result = await postExecute('addon.output', { target: requestedTarget });
        if (!selectedDiagnosticTarget || !targetsMatch(requestedTarget, selectedDiagnosticTarget)) return;
        if (result.success && result.data) {
            updateOutputPane(result.data);
        } else {
            clearOutputPane(result?.error?.message || 'Could not load output for the selected target.');
        }
    } catch (e) {
        if (selectedDiagnosticTarget && targetsMatch(requestedTarget, selectedDiagnosticTarget)) {
            clearOutputPane(`Could not load output for the selected target: ${e.message}`);
        }
        console.log('Failed to fetch addon output:', e);
    }
}

// Load history from database
async function loadHistory() {
    try {
        const res = await fetch('/api/history?limit=100');
        if (isResponseError(res)) {
            const httpError = await extractHttpError(res);
            throw new Error(httpError.message);
        }
        const data = await res.json();
        if (data.history) {
            for (const entry of data.history) {
                const cmd = entry.command;
                if (!commandHistory[cmd]) commandHistory[cmd] = [];

                // Check for duplicates before adding
                const entryTime = new Date(entry.timestamp).getTime();
                const isDuplicate = commandHistory[cmd].some(existing =>
                    new Date(existing.timestamp).getTime() === entryTime
                );

                if (!isDuplicate) {
                    commandHistory[cmd].push({
                        result: entry.result,
                        timestamp: entry.timestamp
                    });
                }
            }
            // Keep the newest entries and point at the latest for each command
            for (const cmd in commandHistory) {
                const entries = commandHistory[cmd];
                if (entries.length > MAX_HISTORY_PER_COMMAND) entries.splice(0, entries.length - MAX_HISTORY_PER_COMMAND);
                historyIndex[cmd] = entries.length - 1;
            }
        }
    } catch (e) {
        console.log('Failed to load history:', e);
    }
}

async function clearHistory(command = null) {
    try {
        const res = await fetch('/api/history/clear', {
            method: 'POST',
            headers: buildJsonHeaders(),
            body: JSON.stringify({ command })
        });
        if (isResponseError(res)) {
            const httpError = await extractHttpError(res);
            throw new Error(httpError.message);
        }
        if (command) {
            commandHistory[command] = [];
            historyIndex[command] = -1;
        } else {
            for (const cmd in commandHistory) {
                commandHistory[cmd] = [];
                historyIndex[cmd] = -1;
            }
        }
        displayCurrentResult();
        showToast('History cleared', command || 'All commands', 'success');
    } catch (e) {
        console.log('Failed to clear history:', e);
        showToast('History not cleared', e.message || 'Request failed', 'error');
    }
}
