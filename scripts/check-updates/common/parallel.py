# SPDX-FileCopyrightText: 2026 BrokenShine <xchai404@gmail.com>
# SPDX-License-Identifier: GPL-3.0-only
"""并行扫描的公共件：线程局部输出捕获 + 共享变量组去重门。

update_versions.py 用 ThreadPoolExecutor 并行检查包时，两个问题必须解决：

1. print 是全局 sys.stdout，几十个工作线程交错写出来无法读。
   ThreadLocalStdout 在 install 后替换 sys.stdout：工作线程写入各自的
   内存缓冲（扫描结束后由主线程逐包、按确定性顺序回放），主线程与原样
   直通真 stdout。
2. 共享变量组（nosdshell 类：同文件多包共用一份 version/source 变量）
   旧逻辑靠「先查重再检查」的串行顺序去重。并行下两个线程会同时开始
   检查同一组，重复出网、重复 clone。SharedGate 用占位事件把并发折叠成
   单人检查、众人等待。
"""

import io
import sys
import threading
from typing import Any, Dict, Optional, Tuple


class ThreadLocalStdout:
    """sys.stdout 代理：主线程直通，工作线程写线程局部缓冲。

    scan_worker 开头调 begin_capture()、结尾调 end_capture() 取回文本。
    未开启捕获的线程（意外情形）直通真 stdout，消息不丢，只是可能交错。
    """

    def __init__(self, real):
        self._real = real
        self._local = threading.local()

    def begin_capture(self) -> None:
        self._local.buffer = io.StringIO()

    def end_capture(self) -> str:
        buffer = getattr(self._local, "buffer", None)
        self._local.buffer = None
        return buffer.getvalue() if buffer is not None else ""

    def write(self, text):
        buffer = getattr(self._local, "buffer", None)
        if buffer is not None:
            return buffer.write(text)
        return self._real.write(text)

    def flush(self):
        buffer = getattr(self._local, "buffer", None)
        if buffer is not None:
            return buffer.flush()
        return self._real.flush()

    # tqdm/requests 等偶尔探测的属性，转发给真 stdout
    def __getattr__(self, name):
        return getattr(self._real, name)


def install_stdout_proxy() -> ThreadLocalStdout:
    """安装线程局部 stdout 代理（幂等），返回代理对象。"""
    if isinstance(sys.stdout, ThreadLocalStdout):
        return sys.stdout
    proxy = ThreadLocalStdout(sys.stdout)
    sys.stdout = proxy
    return proxy


class SharedGate:
    """共享变量组去重门：同 key 并发折叠成一次检查。

    用法（工作线程内）：
        role, event = gate.enter(key)
        if role == "owner":
            ... 执行检查 ...
            gate.finish(key, result)
        else:
            result = event.wait()  # event 是 threading.Event，结果在 gate.result(key)
    """

    def __init__(self) -> None:
        self._lock = threading.Lock()
        self._events: Dict[Any, threading.Event] = {}
        self._results: Dict[Any, Any] = {}

    def enter(self, key) -> Tuple[str, Optional[threading.Event]]:
        """返回 ("owner", None) 或 ("waiter", event)。owner 负责执行检查。"""
        with self._lock:
            if key in self._events:
                return "waiter", self._events[key]
            event = threading.Event()
            self._events[key] = event
            return "owner", None

    def finish(self, key, result) -> None:
        """owner 检查完毕：存结果并唤醒所有 waiter。"""
        with self._lock:
            event = self._events.get(key)
            self._results[key] = result
            if event is not None:
                event.set()

    def result(self, key) -> Any:
        """waiter 在 event.wait() 返回后取结果。"""
        with self._lock:
            return self._results.get(key)

    def clear(self) -> None:
        """整轮扫描结束后清理（防跨轮复用对象时泄漏）。"""
        with self._lock:
            self._events.clear()
            self._results.clear()
