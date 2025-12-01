# 性能优化与监控

> Python CI/CD 工具的性能调优和监控实践

## 目录
- [性能分析基础](#性能分析基础)
- [代码性能优化](#代码性能优化)
- [异步编程优化](#异步编程优化)
- [内存管理优化](#内存管理优化)
- [监控系统设计](#监控系统设计)
- [日志系统优化](#日志系统优化)
- [性能测试自动化](#性能测试自动化)
- [生产环境监控](#生产环境监控)

## 性能分析基础

### 性能分析工具集成

```python
"""性能分析工具集成"""

import cProfile
import pstats
import io
import time
import psutil
import asyncio
from functools import wraps
from typing import Dict, Any, Callable, Optional
from dataclasses import dataclass
from contextlib import contextmanager
import threading
import memory_profiler
import tracemalloc


@dataclass
class PerformanceMetrics:
    """性能指标"""
    execution_time: float
    cpu_usage: float
    memory_usage: float  # MB
    peak_memory: float   # MB
    function_calls: int
    
    def to_dict(self) -> Dict[str, Any]:
        return {
            "execution_time": self.execution_time,
            "cpu_usage": self.cpu_usage,
            "memory_usage": self.memory_usage,
            "peak_memory": self.peak_memory,
            "function_calls": self.function_calls
        }


class PerformanceProfiler:
    """性能分析器"""
    
    def __init__(self):
        self.profiler: Optional[cProfile.Profile] = None
        self.start_time: float = 0
        self.process = psutil.Process()
    
    @contextmanager
    def profile(self, name: str = "operation"):
        """性能分析上下文管理器"""
        # 开始分析
        self.profiler = cProfile.Profile()
        self.profiler.enable()
        
        # 记录开始状态
        self.start_time = time.perf_counter()
        cpu_start = self.process.cpu_percent()
        memory_start = self.process.memory_info().rss / 1024 / 1024  # MB
        
        # 启动内存跟踪
        tracemalloc.start()
        
        try:
            yield self
        finally:
            # 停止分析
            self.profiler.disable()
            
            # 计算指标
            end_time = time.perf_counter()
            cpu_end = self.process.cpu_percent()
            memory_end = self.process.memory_info().rss / 1024 / 1024  # MB
            
            # 获取内存峰值
            current, peak = tracemalloc.get_traced_memory()
            tracemalloc.stop()
            
            # 生成报告
            metrics = PerformanceMetrics(
                execution_time=end_time - self.start_time,
                cpu_usage=(cpu_start + cpu_end) / 2,
                memory_usage=memory_end - memory_start,
                peak_memory=peak / 1024 / 1024,  # 转换为 MB
                function_calls=self._count_function_calls()
            )
            
            print(f"\n=== 性能分析报告: {name} ===")
            print(f"执行时间: {metrics.execution_time:.4f}s")
            print(f"CPU 使用率: {metrics.cpu_usage:.2f}%")
            print(f"内存使用: {metrics.memory_usage:.2f}MB")
            print(f"内存峰值: {metrics.peak_memory:.2f}MB")
            print(f"函数调用: {metrics.function_calls}")
    
    def _count_function_calls(self) -> int:
        """统计函数调用次数"""
        if not self.profiler:
            return 0
        
        s = io.StringIO()
        ps = pstats.Stats(self.profiler, stream=s)
        ps.sort_stats('cumulative')
        
        # 从统计信息中提取总调用次数
        total_calls = sum(stat.totalcalls for stat in ps.stats.values())
        return total_calls
    
    def get_detailed_stats(self) -> str:
        """获取详细统计信息"""
        if not self.profiler:
            return "No profiling data available"
        
        s = io.StringIO()
        ps = pstats.Stats(self.profiler, stream=s)
        ps.sort_stats('cumulative')
        ps.print_stats(20)  # 显示前20个函数
        
        return s.getvalue()


def profile_function(func: Callable) -> Callable:
    """函数性能分析装饰器"""
    @wraps(func)
    def wrapper(*args, **kwargs):
        profiler = PerformanceProfiler()
        
        with profiler.profile(func.__name__):
            result = func(*args, **kwargs)
        
        return result
    
    return wrapper


def profile_async_function(func: Callable) -> Callable:
    """异步函数性能分析装饰器"""
    @wraps(func)
    async def wrapper(*args, **kwargs):
        profiler = PerformanceProfiler()
        
        with profiler.profile(func.__name__):
            result = await func(*args, **kwargs)
        
        return result
    
    return wrapper


# 使用示例
@profile_function
def slow_operation(n: int = 1000000):
    """慢速操作示例"""
    result = []
    for i in range(n):
        result.append(i ** 2)
    return result


@profile_async_function
async def async_slow_operation(n: int = 100000):
    """异步慢速操作示例"""
    result = []
    for i in range(n):
        result.append(i ** 2)
        if i % 10000 == 0:
            await asyncio.sleep(0.001)  # 模拟异步操作
    return result
```

## 代码性能优化

### 高效数据结构和算法

```python
"""高效数据结构和算法优化"""

import bisect
import heapq
import collections
from typing import Dict, List, Set, Optional, Any, Tuple
from dataclasses import dataclass
import numpy as np
from functools import lru_cache
import hashlib


class OptimizedDataStructures:
    """优化的数据结构示例"""
    
    @staticmethod
    def efficient_deduplication(items: List[Any]) -> List[Any]:
        """高效去重，保持顺序"""
        # 使用 dict 从 Python 3.7+ 保证插入顺序
        return list(dict.fromkeys(items))
    
    @staticmethod
    def fast_intersection(list1: List[Any], list2: List[Any]) -> List[Any]:
        """快速求交集"""
        set2 = set(list2)
        return [item for item in list1 if item in set2]
    
    @staticmethod
    def sliding_window_max(arr: List[int], k: int) -> List[int]:
        """滑动窗口最大值 - 优化版本"""
        if not arr or k == 0:
            return []
        
        dq = collections.deque()
        result = []
        
        for i in range(len(arr)):
            # 移除超出窗口的元素
            while dq and dq[0] <= i - k:
                dq.popleft()
            
            # 维护递减队列
            while dq and arr[dq[-1]] <= arr[i]:
                dq.pop()
            
            dq.append(i)
            
            # 添加结果
            if i >= k - 1:
                result.append(arr[dq[0]])
        
        return result


class CacheOptimization:
    """缓存优化策略"""
    
    def __init__(self):
        self._cache: Dict[str, Any] = {}
        self._cache_stats = {"hits": 0, "misses": 0}
    
    @lru_cache(maxsize=1000)
    def expensive_computation(self, n: int) -> int:
        """使用 LRU 缓存的昂贵计算"""
        # 模拟复杂计算
        result = 0
        for i in range(n):
            result += i ** 2
        return result
    
    def cache_with_ttl(self, key: str, value: Any, ttl_seconds: int = 300):
        """带 TTL 的缓存实现"""
        import time
        
        expires_at = time.time() + ttl_seconds
        self._cache[key] = {
            "value": value,
            "expires_at": expires_at
        }
    
    def get_cached(self, key: str) -> Optional[Any]:
        """获取缓存值"""
        import time
        
        if key not in self._cache:
            self._cache_stats["misses"] += 1
            return None
        
        cached_item = self._cache[key]
        if time.time() > cached_item["expires_at"]:
            del self._cache[key]
            self._cache_stats["misses"] += 1
            return None
        
        self._cache_stats["hits"] += 1
        return cached_item["value"]
    
    def cache_hit_rate(self) -> float:
        """计算缓存命中率"""
        total = self._cache_stats["hits"] + self._cache_stats["misses"]
        return self._cache_stats["hits"] / total if total > 0 else 0.0


class BatchProcessor:
    """批处理优化器"""
    
    def __init__(self, batch_size: int = 1000):
        self.batch_size = batch_size
    
    def process_in_batches(self, items: List[Any], processor: callable) -> List[Any]:
        """批量处理数据"""
        results = []
        
        for i in range(0, len(items), self.batch_size):
            batch = items[i:i + self.batch_size]
            batch_results = processor(batch)
            results.extend(batch_results)
        
        return results
    
    async def async_batch_process(
        self, 
        items: List[Any], 
        async_processor: callable,
        max_concurrent: int = 10
    ) -> List[Any]:
        """异步批量处理"""
        semaphore = asyncio.Semaphore(max_concurrent)
        
        async def process_batch(batch):
            async with semaphore:
                return await async_processor(batch)
        
        # 分批处理
        batches = [
            items[i:i + self.batch_size] 
            for i in range(0, len(items), self.batch_size)
        ]
        
        # 并发执行所有批次
        results = await asyncio.gather(*[process_batch(batch) for batch in batches])
        
        # 合并结果
        final_results = []
        for batch_result in results:
            final_results.extend(batch_result)
        
        return final_results


# 字符串和文本处理优化
class TextProcessingOptimizer:
    """文本处理优化"""
    
    @staticmethod
    def efficient_string_join(strings: List[str]) -> str:
        """高效字符串拼接"""
        # 使用 join() 而不是 += 操作
        return ''.join(strings)
    
    @staticmethod
    def bulk_string_replace(text: str, replacements: Dict[str, str]) -> str:
        """批量字符串替换"""
        for old, new in replacements.items():
            text = text.replace(old, new)
        return text
    
    @staticmethod
    def fast_hash(text: str, algorithm: str = "md5") -> str:
        """快速哈希计算"""
        hash_obj = hashlib.new(algorithm)
        hash_obj.update(text.encode('utf-8'))
        return hash_obj.hexdigest()
    
    @staticmethod
    def memory_efficient_file_processing(file_path: str, chunk_size: int = 8192) -> int:
        """内存高效的文件处理"""
        line_count = 0
        
        with open(file_path, 'r', encoding='utf-8') as f:
            while True:
                chunk = f.read(chunk_size)
                if not chunk:
                    break
                line_count += chunk.count('\n')
        
        return line_count


# 数值计算优化
class NumericalOptimizer:
    """数值计算优化"""
    
    @staticmethod
    def vectorized_operations(data: List[float]) -> Dict[str, float]:
        """向量化操作"""
        arr = np.array(data)
        
        return {
            "mean": np.mean(arr),
            "std": np.std(arr),
            "median": np.median(arr),
            "percentile_95": np.percentile(arr, 95)
        }
    
    @staticmethod
    def fast_statistics(data: List[float]) -> Dict[str, float]:
        """快速统计计算"""
        if not data:
            return {}
        
        # 一次遍历计算多个统计值
        n = len(data)
        sum_val = sum(data)
        mean_val = sum_val / n
        
        # 计算方差和标准差
        variance = sum((x - mean_val) ** 2 for x in data) / n
        std_val = variance ** 0.5
        
        # 排序后计算中位数和百分位数
        sorted_data = sorted(data)
        median_val = sorted_data[n // 2] if n % 2 == 1 else (sorted_data[n // 2 - 1] + sorted_data[n // 2]) / 2
        
        return {
            "count": n,
            "sum": sum_val,
            "mean": mean_val,
            "std": std_val,
            "median": median_val,
            "min": sorted_data[0],
            "max": sorted_data[-1]
        }
```

## 异步编程优化

### 高效异步模式

```python
"""异步编程优化模式"""

import asyncio
import aiohttp
import aiofiles
from typing import List, Dict, Any, Callable, Optional, Coroutine
from dataclasses import dataclass
import time
from contextlib import asynccontextmanager
import weakref


@dataclass
class AsyncTask:
    """异步任务"""
    name: str
    coro: Coroutine
    timeout: Optional[float] = None
    retries: int = 0
    priority: int = 0


class AsyncTaskManager:
    """异步任务管理器"""
    
    def __init__(self, max_concurrent: int = 100):
        self.max_concurrent = max_concurrent
        self.semaphore = asyncio.Semaphore(max_concurrent)
        self.active_tasks: Dict[str, asyncio.Task] = {}
        self._task_results: Dict[str, Any] = {}
    
    async def execute_task(self, task: AsyncTask) -> Any:
        """执行单个任务"""
        async with self.semaphore:
            try:
                if task.timeout:
                    result = await asyncio.wait_for(task.coro, timeout=task.timeout)
                else:
                    result = await task.coro
                
                self._task_results[task.name] = {"status": "success", "result": result}
                return result
                
            except asyncio.TimeoutError:
                self._task_results[task.name] = {"status": "timeout", "error": "Task timed out"}
                raise
            except Exception as e:
                self._task_results[task.name] = {"status": "error", "error": str(e)}
                raise
    
    async def execute_batch(self, tasks: List[AsyncTask]) -> Dict[str, Any]:
        """批量执行任务"""
        # 按优先级排序
        sorted_tasks = sorted(tasks, key=lambda t: t.priority, reverse=True)
        
        # 创建任务协程
        task_coros = [self.execute_task(task) for task in sorted_tasks]
        
        # 并发执行
        try:
            results = await asyncio.gather(*task_coros, return_exceptions=True)
            
            # 整理结果
            task_results = {}
            for task, result in zip(sorted_tasks, results):
                if isinstance(result, Exception):
                    task_results[task.name] = {"status": "error", "error": str(result)}
                else:
                    task_results[task.name] = {"status": "success", "result": result}
            
            return task_results
            
        except Exception as e:
            print(f"Batch execution failed: {e}")
            return {}
    
    def get_task_status(self, task_name: str) -> Dict[str, Any]:
        """获取任务状态"""
        return self._task_results.get(task_name, {"status": "not_found"})


class ConnectionPool:
    """异步连接池"""
    
    def __init__(self, max_connections: int = 100):
        self.max_connections = max_connections
        self.semaphore = asyncio.Semaphore(max_connections)
        self._session: Optional[aiohttp.ClientSession] = None
    
    async def __aenter__(self):
        connector = aiohttp.TCPConnector(
            limit=self.max_connections,
            limit_per_host=20,
            keepalive_timeout=30,
            enable_cleanup_closed=True
        )
        
        timeout = aiohttp.ClientTimeout(total=30, connect=10)
        
        self._session = aiohttp.ClientSession(
            connector=connector,
            timeout=timeout,
            headers={"User-Agent": "CI-Tools/1.0"}
        )
        
        return self
    
    async def __aexit__(self, exc_type, exc_val, exc_tb):
        if self._session:
            await self._session.close()
    
    async def request(self, method: str, url: str, **kwargs) -> Dict[str, Any]:
        """发起 HTTP 请求"""
        async with self.semaphore:
            async with self._session.request(method, url, **kwargs) as response:
                return {
                    "status": response.status,
                    "headers": dict(response.headers),
                    "data": await response.text()
                }
    
    async def batch_requests(self, requests: List[Dict[str, Any]]) -> List[Dict[str, Any]]:
        """批量 HTTP 请求"""
        tasks = []
        
        for req in requests:
            method = req.get("method", "GET")
            url = req["url"]
            kwargs = {k: v for k, v in req.items() if k not in ["method", "url"]}
            
            task = self.request(method, url, **kwargs)
            tasks.append(task)
        
        results = await asyncio.gather(*tasks, return_exceptions=True)
        
        formatted_results = []
        for i, result in enumerate(results):
            if isinstance(result, Exception):
                formatted_results.append({
                    "request_index": i,
                    "status": "error",
                    "error": str(result)
                })
            else:
                formatted_results.append({
                    "request_index": i,
                    "status": "success",
                    **result
                })
        
        return formatted_results


class AsyncFileProcessor:
    """异步文件处理器"""
    
    @staticmethod
    async def read_file_async(file_path: str) -> str:
        """异步读取文件"""
        async with aiofiles.open(file_path, mode='r', encoding='utf-8') as f:
            return await f.read()
    
    @staticmethod
    async def write_file_async(file_path: str, content: str) -> None:
        """异步写入文件"""
        async with aiofiles.open(file_path, mode='w', encoding='utf-8') as f:
            await f.write(content)
    
    @staticmethod
    async def process_files_batch(file_paths: List[str], processor: Callable[[str], str]) -> Dict[str, Any]:
        """批量处理文件"""
        results = {}
        
        async def process_single_file(path: str) -> Tuple[str, str]:
            content = await AsyncFileProcessor.read_file_async(path)
            processed_content = processor(content)
            return path, processed_content
        
        # 并发处理所有文件
        tasks = [process_single_file(path) for path in file_paths]
        file_results = await asyncio.gather(*tasks, return_exceptions=True)
        
        for path, result in zip(file_paths, file_results):
            if isinstance(result, Exception):
                results[path] = {"status": "error", "error": str(result)}
            else:
                file_path, processed_content = result
                results[file_path] = {"status": "success", "content": processed_content}
        
        return results


# 异步生产者-消费者模式
class AsyncQueue:
    """高性能异步队列"""
    
    def __init__(self, maxsize: int = 1000):
        self.queue: asyncio.Queue = asyncio.Queue(maxsize=maxsize)
        self.processed_count = 0
        self.error_count = 0
    
    async def producer(self, items: List[Any], delay: float = 0.01):
        """生产者"""
        for item in items:
            await self.queue.put(item)
            await asyncio.sleep(delay)  # 控制生产速度
        
        # 发送结束信号
        await self.queue.put(None)
    
    async def consumer(self, processor: Callable[[Any], Coroutine], consumer_id: int = 0):
        """消费者"""
        while True:
            try:
                item = await self.queue.get()
                
                if item is None:  # 结束信号
                    await self.queue.put(None)  # 传递给其他消费者
                    break
                
                # 处理项目
                await processor(item)
                self.processed_count += 1
                
                self.queue.task_done()
                
            except Exception as e:
                print(f"Consumer {consumer_id} error: {e}")
                self.error_count += 1
                self.queue.task_done()
    
    async def run_pipeline(
        self, 
        items: List[Any], 
        processor: Callable[[Any], Coroutine],
        num_consumers: int = 3
    ) -> Dict[str, int]:
        """运行生产者-消费者管道"""
        # 启动生产者
        producer_task = asyncio.create_task(self.producer(items))
        
        # 启动多个消费者
        consumer_tasks = [
            asyncio.create_task(self.consumer(processor, i))
            for i in range(num_consumers)
        ]
        
        # 等待所有任务完成
        await producer_task
        await self.queue.join()  # 等待所有项目被处理
        
        # 取消消费者任务
        for task in consumer_tasks:
            task.cancel()
        
        await asyncio.gather(*consumer_tasks, return_exceptions=True)
        
        return {
            "processed": self.processed_count,
            "errors": self.error_count,
            "total": len(items)
        }


# 使用示例和性能测试
async def performance_comparison_example():
    """性能对比示例"""
    
    # 模拟处理函数
    async def slow_process(item: Any) -> str:
        await asyncio.sleep(0.1)  # 模拟耗时操作
        return f"processed_{item}"
    
    def sync_process_list(items: List[Any]) -> List[str]:
        """同步处理"""
        import time
        results = []
        for item in items:
            time.sleep(0.1)  # 模拟耗时操作
            results.append(f"processed_{item}")
        return results
    
    async def async_process_list(items: List[Any]) -> List[str]:
        """异步并发处理"""
        tasks = [slow_process(item) for item in items]
        return await asyncio.gather(*tasks)
    
    # 测试数据
    test_items = list(range(20))
    
    # 同步处理测试
    start_time = time.perf_counter()
    sync_results = sync_process_list(test_items)
    sync_time = time.perf_counter() - start_time
    
    # 异步处理测试
    start_time = time.perf_counter()
    async_results = await async_process_list(test_items)
    async_time = time.perf_counter() - start_time
    
    print(f"同步处理时间: {sync_time:.2f}s")
    print(f"异步处理时间: {async_time:.2f}s")
    print(f"性能提升: {sync_time / async_time:.2f}x")
    
    # 使用队列处理测试
    queue_processor = AsyncQueue()
    
    start_time = time.perf_counter()
    queue_results = await queue_processor.run_pipeline(test_items, slow_process, num_consumers=5)
    queue_time = time.perf_counter() - start_time
    
    print(f"队列处理时间: {queue_time:.2f}s")
    print(f"队列处理结果: {queue_results}")


if __name__ == "__main__":
    asyncio.run(performance_comparison_example())
```

继续下一部分...