"""Owner-authorized native smoke benchmark; no terminal or trading calls."""
import json
import time
import urllib.request
import hashlib
import statistics
import sys
from pathlib import Path

OUT = Path(__file__).parent
CONFIG = Path('C:/Users/Administrator/.gemini/config/mcp_config.json')

class Editor:
    def __init__(self):
        self.config = json.loads(CONFIG.read_text(encoding='utf-8-sig'))['mcpServers']['metaeditor']
        assert self.config['serverUrl'] == 'http://127.0.0.1:22345/mcp'
        self.headers = {**self.config.get('headers', {}), 'Content-Type': 'application/json', 'Accept': 'application/json, text/event-stream'}
        self.seq = 0
        self.rpc('initialize', {'protocolVersion': '2025-06-18', 'capabilities': {}, 'clientInfo': {'name': 'eax-smoke-evidence', 'version': '1'}})
        self.rpc('notifications/initialized', {}, notification=True)

    def rpc(self, method, params, notification=False):
        self.seq += 1
        data = {'jsonrpc': '2.0', 'method': method, 'params': params}
        if not notification:
            data['id'] = self.seq
        req = urllib.request.Request(self.config['serverUrl'], data=json.dumps(data).encode(), headers=self.headers)
        with urllib.request.urlopen(req, timeout=60) as response:
            if response.headers.get('Mcp-Session-Id'):
                self.headers['Mcp-Session-Id'] = response.headers['Mcp-Session-Id']
            text = response.read().decode()
        if not text:
            return {}
        result = json.loads(text) if text.startswith('{') else [json.loads(line[6:]) for line in text.splitlines() if line.startswith('data: ')][-1]
        if 'error' in result:
            raise RuntimeError(result['error'])
        return result.get('result', {})

    def tool(self, name, arguments):
        assert name in {'get_workspace_info', 'read_file', 'write_file', 'compile_file', 'list_directory'}
        return self.rpc('tools/call', {'name': name, 'arguments': arguments})

if __name__ == '__main__':
    editor = Editor()
    workspace = editor.tool('get_workspace_info', {})
    # Exclude community account identity from persisted output.
    structured = workspace.get('structuredContent')
    if structured:
        structured.pop('community', None)
        if '--run' not in sys.argv:
            print(json.dumps(structured, indent=2))
    else:
        print(json.dumps(workspace, indent=2))
    if '--run' in sys.argv:
        root = structured['workspace']['temp_folder'] + '\\EAXTooling' + str(time.time_ns())
        fixtures = {n: Path('mql5/Scripts/smoke/' + n + '.mq5').read_text() for n in ['SmokeOk', 'SmokeFail']}
        records = []
        for pair in range(1, 4):
            for mode in (['A', 'B'] if pair % 2 else ['B', 'A']):
                setup_start = time.perf_counter()
                client = Editor()
                client.tool('get_workspace_info', {})
                setup = time.perf_counter() - setup_start
                for fixture, content in fixtures.items():
                    path = root + '\\' + str(pair) + mode + '\\' + fixture + '.mq5'
                    start = time.perf_counter()
                    written = client.tool('write_file', {'path': path, 'content': content, 'encoding': 'utf-8', 'overwrite': False})
                    assert not written.get('isError'), written
                    result = client.tool('compile_file', {'path': path})
                    seconds = time.perf_counter() - start
                    text = '\n'.join(x.get('text', '') for x in result.get('content', []))
                    expected = ('Compilation succeeded: 0 errors, 0 warnings' in text) if fixture == 'SmokeOk' else ('Compilation failed:' in text and 'semicolon expected' in text)
                    record = dict(pair=pair, mode=mode, fixture=fixture, path=path, source_sha256=hashlib.sha256(content.encode()).hexdigest(), setup_seconds=setup, seconds=seconds, native_tool_calls=2, expected_met=expected, result=result)
                    records.append(record)
                    (OUT / 'native-results.json').write_text(json.dumps(records, indent=2))
                    print(json.dumps({k:v for k,v in record.items() if k not in ['result', 'path']}), flush=True)
                    assert expected, text
        print('NATIVE_COMPLETE', len(records), 'medians', {m: statistics.median(r['seconds'] for r in records if r['mode']==m) for m in ['A','B']}, flush=True)
