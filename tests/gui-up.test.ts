// gui-up.sh 测试：以 PATH 桩命令（dsh、netstat、cygpath、taskkill）与临时
// DSH_HOME 运行脚本，断言端口选择、占用回退、实际端口导出与失败退出。
import { spawnSync } from 'node:child_process';
import {
  chmodSync,
  existsSync,
  mkdirSync,
  mkdtempSync,
  readFileSync,
  rmSync,
  writeFileSync,
} from 'node:fs';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { afterEach, beforeEach, describe, expect, it } from 'vitest';

/** 仓库根目录（tests/ 的上一级）。 */
const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const SCRIPT = path.join(ROOT, '.dsh', 'skills', 'real-device-test', 'scripts', 'gui-up.sh');

/** 桩命令脚本；netstat 仅报告 FAKE_OCCUPIED_PORT，dsh 按 --port 写访问地址，0 映射为 FAKE_FREE_PORT。 */
const STUBS: Record<string, string> = {
  cygpath: '#!/bin/sh\nshift\necho "$1"\n',
  netstat:
    '#!/bin/sh\n[ -n "${FAKE_OCCUPIED_PORT:-}" ] && echo "TCP 127.0.0.1:$FAKE_OCCUPIED_PORT 0.0.0.0:0 LISTENING 9999"\nexit 0\n',
  taskkill: '#!/bin/sh\necho "$@" >> "$FAKE_TASKKILL_FILE"\n',
  dsh: [
    '#!/bin/sh',
    'echo "$@" > "$FAKE_DSH_ARGS_FILE"',
    'port=""',
    'prev=""',
    'for arg in "$@"; do',
    '  if [ "$prev" = "--port" ]; then port=$arg; fi',
    '  prev=$arg',
    'done',
    'if [ -n "${FAKE_LOG_BODY:-}" ]; then',
    '  printf \'%s\\n\' "$FAKE_LOG_BODY" > gui-run.log',
    'else',
    '  if [ "$port" = "0" ]; then port=$FAKE_FREE_PORT; fi',
    '  echo "http://127.0.0.1:$port/?token=fake-token" > gui-run.log',
    'fi',
    '',
  ].join('\n'),
};

interface RunResult {
  status: number | null;
  stdout: string;
  stderr: string;
}

describe('gui-up.sh 端口选择', { timeout: 30_000 }, () => {
  let base: string;
  let binDir: string;
  let homeDir: string;
  let argsFile: string;
  let taskkillFile: string;

  beforeEach(() => {
    base = mkdtempSync(path.join(tmpdir(), 'rdt-gui-up-'));
    binDir = path.join(base, 'bin');
    homeDir = path.join(base, 'home');
    argsFile = path.join(base, 'dsh-args.txt');
    taskkillFile = path.join(base, 'taskkill-args.txt');
    mkdirSync(binDir);
    mkdirSync(path.join(homeDir, 'profiles', 'rdt-test'), { recursive: true });
    for (const [name, body] of Object.entries(STUBS)) {
      const file = path.join(binDir, name);
      writeFileSync(file, body);
      chmodSync(file, 0o755);
    }
  });

  afterEach(() => {
    rmSync(base, { recursive: true, force: true });
  });

  /** 运行 gui-up.sh，桩目录放在 PATH 首位。 */
  function run(args: string[], env: Record<string, string> = {}): RunResult {
    const res = spawnSync('bash', [SCRIPT, 'rdt-test', ...args], {
      cwd: base,
      encoding: 'utf8',
      env: {
        ...process.env,
        PATH: `${binDir}${path.delimiter}${process.env.PATH ?? ''}`,
        DSH_HOME: homeDir,
        RDT_GUI_WAIT: '1',
        FAKE_DSH_ARGS_FILE: argsFile,
        FAKE_TASKKILL_FILE: taskkillFile,
        FAKE_FREE_PORT: '45678',
        ...env,
      },
    });
    return { status: res.status, stdout: res.stdout ?? '', stderr: res.stderr ?? '' };
  }

  /** 读取桩 dsh 记录的命令行参数。 */
  function dshArgs(): string {
    return existsSync(argsFile) ? readFileSync(argsFile, 'utf8').trim() : '';
  }

  it('端口空闲时使用期望端口并导出', () => {
    const res = run(['3456'], { FAKE_OCCUPIED_PORT: '9999' });
    expect(res.status).toBe(0);
    expect(dshArgs()).toContain('--port 3456');
    expect(res.stdout).toContain('export RDT_GUI_PORT=3456');
    expect(res.stdout).toContain("export RDT_GUI_URL='http://127.0.0.1:3456/?token=fake-token'");
    expect(existsSync(taskkillFile)).toBe(false);
  });

  it('端口被占用时改由系统分配并导出实际端口', () => {
    const res = run(['3456'], { FAKE_OCCUPIED_PORT: '3456' });
    expect(res.status).toBe(0);
    expect(dshArgs()).toContain('--port 0');
    expect(res.stdout).toContain('export RDT_GUI_PORT=45678');
    expect(res.stdout).toContain("export RDT_GUI_URL='http://127.0.0.1:45678/?token=fake-token'");
    expect(existsSync(taskkillFile)).toBe(false);
  });

  it('端口按命令行参数、RDT_GUI_PORT、默认 3210 顺序取值', () => {
    const fromEnv = run([], { RDT_GUI_PORT: '4321', FAKE_OCCUPIED_PORT: '9999' });
    expect(fromEnv.stdout).toContain('export RDT_GUI_PORT=4321');

    const fromArg = run(['4322'], { RDT_GUI_PORT: '4321', FAKE_OCCUPIED_PORT: '9999' });
    expect(fromArg.stdout).toContain('export RDT_GUI_PORT=4322');

    const fromDefault = run([], { FAKE_OCCUPIED_PORT: '9999' });
    expect(fromDefault.stdout).toContain('export RDT_GUI_PORT=3210');
  });

  it('日志缺少地址与 token 时失败', () => {
    const res = run(['3456'], { FAKE_OCCUPIED_PORT: '9999', FAKE_LOG_BODY: 'startup failed' });
    expect(res.status).toBe(1);
    expect(res.stderr).toContain('GUI 启动失败');
  });

  it('系统分配端口且日志无访问地址时失败', () => {
    const res = run(['3456'], { FAKE_OCCUPIED_PORT: '3456', FAKE_LOG_BODY: 'token=fake-token' });
    expect(res.status).toBe(1);
    expect(res.stderr).toContain('无法从日志确定 GUI 端口');
  });
});
