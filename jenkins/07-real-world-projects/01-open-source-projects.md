# Open Source Projects for Learning Scripted Jenkins Pipeline

Learning from existing high-quality open-source projects is one of the best ways to master Scripted Jenkins Pipeline and Shared Libraries. Below is a curated list of excellent repositories to study, categorized by their learning value.

## 1. The Official "Textbook"
### [jenkinsci/pipeline-examples](https://github.com/jenkinsci/pipeline-examples)
**Why study this?**
This is the official collection of examples from the Jenkins project. It is the best starting point because the examples are isolated and focused on specific features.

**What to look for:**
*   **`pipeline-examples/`**: Small, copy-pasteable snippets for specific tasks (e.g., "How to run jobs in parallel", "How to push to Git").
*   **`global-library-examples/`**: Simple implementations of Shared Libraries.
*   **`jenkinsfile-examples/`**: Full `Jenkinsfile` examples showing how different projects structure their build logic.

**Key Files to Read:**
*   `pipeline-examples/parallel-from-list/parallelFromList.groovy`: Learn how to dynamically generate parallel stages from a list of strings.
*   `pipeline-examples/push-git-repo/pushGitRepo.groovy`: Learn the tricky syntax for git authentication and pushing tags inside a pipeline.

---

## 2. The "Enterprise Grade" Shared Library
### [fabric8io/jenkins-pipeline-library](https://github.com/fabric8io/jenkins-pipeline-library)
**Why study this?**
Fabric8 (a Kubernetes development platform) has one of the most mature and complex Shared Libraries in existence. It demonstrates how to wrap complex logic (Kubernetes deployments, release management) into simple one-line commands for developers.

**What to look for:**
*   **Abstraction:** See how they hide complex `kubectl` and Docker commands behind simple Groovy functions.
*   **`vars/` vs `src/`:** Study how they separate the "step definitions" (in `vars`) from the heavy logic classes (in `src`).
*   **Testing:** They have unit tests for their pipeline code, which is a rare and advanced practice.

---

## 3. How Jenkins Builds Jenkins
### [jenkins-infra/pipeline-library](https://github.com/jenkins-infra/pipeline-library)
**Why study this?**
This is the library used by the Jenkins project itself to build plugins and Jenkins core. It is a production-grade example of managing a massive ecosystem of related projects.

**What to look for:**
*   **`buildPlugin()`**: A famous function used by thousands of Jenkins plugins. It auto-discovers the project type (Maven/Gradle) and runs the appropriate build.
*   **Error Handling:** Robust error catching and notification logic.
*   **Linux/Windows Compatibility:** Handling cross-platform build nodes.

---

## 4. Docker's Own Pipelines
### [docker/jenkins-pipeline-scripts](https://github.com/docker/jenkins-pipeline-scripts)
**Why study this?**
If you are interested in Docker integration (which matches your architecture), seeing how Docker Inc. manages their own pipelines is invaluable.

**What to look for:**
*   **Docker-in-Docker:** Advanced handling of Docker sockets and containers inside pipelines.
*   **Cleanup:** How to ensure resources are cleaned up after complex container operations.

---

## 5. Study Guide: How to Read These Repositories

When analyzing these projects, focus on these three layers:

# 学习 Scripted Jenkins Pipeline 的开源项目（中文指南）

从优秀的开源项目中学习，是掌握 Scripted Jenkins Pipeline 和 Shared Libraries 的最快方法之一。下文在保留原始链接与要点的同时，提供了中文说明与更多推荐项目，便于阅读与实践。

## 1. 官方示例 "教材"
### [jenkinsci/pipeline-examples](https://github.com/jenkinsci/pipeline-examples)
为什么要看？
这是 Jenkins 官方维护的一组示例，示例粒度小、针对性强，是入门的最好起点。

看什么？
- `pipeline-examples/`：可复制粘贴的小片段（例如并行执行、推送 Git 等）。
- `global-library-examples/`：Shared Libraries 的简单实现示例。
- `jenkinsfile-examples/`：完整的 `Jenkinsfile` 示例，展示不同项目如何组织构建逻辑。

重点阅读文件：
- `pipeline-examples/parallel-from-list/parallelFromList.groovy`：学习如何从字符串列表动态生成并行 stage。
- `pipeline-examples/push-git-repo/pushGitRepo.groovy`：学习在流水线中进行 Git 认证与推送的常见陷阱与写法。

---

## 2. 企业级 Shared Library 示例
### [fabric8io/jenkins-pipeline-library](https://github.com/fabric8io/jenkins-pipeline-library)
为什么要看？
Fabric8 的库非常成熟，演示了如何将复杂的 Kubernetes 部署、发布管理等逻辑封装成对开发者友好的简单步骤。

看什么？
- 抽象化：如何把复杂的 `kubectl` / Docker 操作封装成简单 Groovy 步骤。
- `vars/` 与 `src/` 的分工：如何把步骤定义与重逻辑类分离。
- 测试：他们为流水线代码写了单元测试，值得学习。

---

## 3. Jenkins 自己如何构建 Jenkins
### [jenkins-infra/pipeline-library](https://github.com/jenkins-infra/pipeline-library)
为什么要看？
这是 Jenkins 项目自身用于构建插件与核心的共享库，是大规模生态的生产级范例。

看什么？
- `buildPlugin()`：自动识别项目类型（Maven/Gradle）并执行相应构建的经典函数。
- 错误处理：健壮的错误捕获与通知逻辑。
- 跨平台：如何兼顾 Linux 与 Windows 节点的差异。

---

## 4. Docker 官方的流水线实践
### [docker/jenkins-pipeline-scripts](https://github.com/docker/jenkins-pipeline-scripts)
为什么要看？
如果你关心 Docker 与流水线的结合（例如在容器内构建），Docker 官方的实现很有参考价值。

看什么？
- Docker-in-Docker 的处理方式与安全考虑。
- 复杂容器操作后的清理策略（确保不会泄露资源）。

---

## 额外推荐（值得深入阅读的开源 Jenkins 项目）
下面这些项目覆盖了插件开发、流水线模型、Kubernetes 集成、UI（Blue Ocean）、以及配置即代码等主题，适合系统化学习：

- [jenkinsci/jenkins](https://github.com/jenkinsci/jenkins)
    - Jenkins 核心仓库。学习插件生命周期、扩展点（Extension Points）以及核心架构概念。

- [jenkinsci/job-dsl-plugin](https://github.com/jenkinsci/job-dsl-plugin)
    - Job DSL 插件：通过代码化方式生成和管理经典式任务，适合理解「代码生成 Jenkins 任务」的思路。

- [jenkinsci/blueocean-plugin](https://github.com/jenkinsci/blueocean-plugin)
    - Blue Ocean：更现代的 Jenkins UI 与流水线可视化实现，阅读前端与后端交互可学到如何展示流水线状态与步骤。

- [jenkinsci/configuration-as-code-plugin](https://github.com/jenkinsci/configuration-as-code-plugin)
    - JCasC（Configuration as Code）：将 Jenkins 配置以 YAML 管理的实现，学习如何把基础设施配置成代码。

- [jenkinsci/kubernetes-plugin](https://github.com/jenkinsci/kubernetes-plugin)
    - Kubernetes 插件：学习如何动态调度 agent、Pod 模板与容器化构建的整合方式。

- [jenkinsci/credentials-binding-plugin](https://github.com/jenkinsci/credentials-binding-plugin)
    - 凭证管理与注入：学习在流水线中安全地使用凭证的最佳实践。

- [jenkinsci/workflow-cps-plugin](https://github.com/jenkinsci/workflow-cps-plugin)
    - Pipeline（Workflow）核心的一部分，理解 Groovy CPS 转换与流水线执行模型的实现细节（较高难度）。

- [jenkinsci/pipeline-model-definition-plugin](https://github.com/jenkinsci/pipeline-model-definition-plugin)
    - Declarative Pipeline 的解析与实现，适合比较 Scripted 与 Declarative 两种风格的差异与实现。

（以上项目均为 GitHub 上的活跃项目，建议 clone 到本地并按「Jenkinsfile / vars / src」的顺序阅读）

---

## 如何高效阅读这些仓库（学习建议，中文）
当你分析这些项目时，请把注意力聚焦到三个层次：

### 层次 1：`Jenkinsfile`
- 在仓库根目录查找 `Jenkinsfile`。
- 目标：理解流水线如何调用共享库与参数化构建。
- 好的流水线通常更像配置，而不是大量业务代码——关注它们如何把复杂度交给库来处理。

示例：
```groovy
@Library('my-shared-lib') _
standardBuild {
        type = 'maven'
        jdk = '11'
}
```

### 层次 2：`vars/` 目录（全局步骤定义）
- 查阅 `vars/` 下的脚本，寻找 `def call(Map config = [:])` 的入口函数。
- 目标：理解如何把可复用步骤暴露给 `Jenkinsfile`，以及如何处理默认配置与传参。

### 层次 3：`src/` 目录（类与复杂逻辑）
- 如果 `vars/` 里逻辑较复杂，会把主要实现放在 `src/org/...` 里作为类。
- 目标：学习面向对象设计在流水线代码里的应用，如何做 API 抽象、网络调用、数据处理等。

---

## 下一步（建议）
- 我可以把上面的中文翻译与扩展内容直接写回到 `jenkins/07-real-world-projects/01-open-source-projects.md`（已准备好）；
- 如果你希望，我还可以：
    - 在每个推荐仓库下附上「快速阅读清单」（例如先看哪个文件、哪些函数）；
    - 帮你把这些仓库 clone 到本地并列出关键文件路径；
    - 将更改提交为 Git commit（需你确认提交信息）。

---

## 原始英文内容（备份）

````markdown
# Open Source Projects for Learning Scripted Jenkins Pipeline

Learning from existing high-quality open-source projects is one of the best ways to master Scripted Jenkins Pipeline and Shared Libraries. Below is a curated list of excellent repositories to study, categorized by their learning value.

## 1. The Official "Textbook"
### [jenkinsci/pipeline-examples](https://github.com/jenkinsci/pipeline-examples)
**Why study this?**
This is the official collection of examples from the Jenkins project. It is the best starting point because the examples are isolated and focused on specific features.

**What to look for:**
*   **`pipeline-examples/`**: Small, copy-pasteable snippets for specific tasks (e.g., "How to run jobs in parallel", "How to push to Git").
*   **`global-library-examples/`**: Simple implementations of Shared Libraries.
*   **`jenkinsfile-examples/`**: Full `Jenkinsfile` examples showing how different projects structure their build logic.

**Key Files to Read:**
*   `pipeline-examples/parallel-from-list/parallelFromList.groovy`: Learn how to dynamically generate parallel stages from a list of strings.
*   `pipeline-examples/push-git-repo/pushGitRepo.groovy`: Learn the tricky syntax for git authentication and pushing tags inside a pipeline.

---

## 2. The "Enterprise Grade" Shared Library
### [fabric8io/jenkins-pipeline-library](https://github.com/fabric8io/jenkins-pipeline-library)
**Why study this?**
Fabric8 (a Kubernetes development platform) has one of the most mature and complex Shared Libraries in existence. It demonstrates how to wrap complex logic (Kubernetes deployments, release management) into simple one-line commands for developers.

**What to look for:**
*   **Abstraction:** See how they hide complex `kubectl` and Docker commands behind simple Groovy functions.
*   **`vars/` vs `src/`:** Study how they separate the "step definitions" (in `vars`) from the heavy logic classes (in `src`).
*   **Testing:** They have unit tests for their pipeline code, which is a rare and advanced practice.

---

## 3. How Jenkins Builds Jenkins
### [jenkins-infra/pipeline-library](https://github.com/jenkins-infra/pipeline-library)
**Why study this?**
This is the library used by the Jenkins project itself to build plugins and Jenkins core. It is a production-grade example of managing a massive ecosystem of related projects.

**What to look for:**
*   **`buildPlugin()`**: A famous function used by thousands of Jenkins plugins. It auto-discovers the project type (Maven/Gradle) and runs the appropriate build.
*   **Error Handling:** Robust error catching and notification logic.
*   **Linux/Windows Compatibility:** Handling cross-platform build nodes.

---

## 4. Docker's Own Pipelines
### [docker/jenkins-pipeline-scripts](https://github.com/docker/jenkins-pipeline-scripts)
**Why study this?**
If you are interested in Docker integration (which matches your architecture), seeing how Docker Inc. manages their own pipelines is invaluable.

**What to look for:**
*   **Docker-in-Docker:** Advanced handling of Docker sockets and containers inside pipelines.
*   **Cleanup:** How to ensure resources are cleaned up after complex container operations.

---

## 5. Study Guide: How to Read These Repositories

When analyzing these projects, focus on these three layers:

### Level 1: The `Jenkinsfile`
Look for files named `Jenkinsfile` in the root of repositories.
*   **Goal:** Understand how they call the library.
*   **Pattern:** `Running a build` vs `Defining logic`. Good pipelines usually look like configuration, not code.
        ```groovy
        @Library('my-shared-lib') _
        standardBuild {
                type = 'maven'
                jdk = '11'
        }
        ```

### Level 2: The `vars/` Directory (Global Variables)
Look inside the `vars/` folder of the shared library.
*   **Goal:** Understand how custom steps are created.
*   **Pattern:** Look for `def call(Map config = [:])`. This is the entry point that allows a file named `standardBuild.groovy` to be called as `standardBuild(...)` in the Jenkinsfile.

### Level 3: The `src/` Directory (Classes)
Look inside `src/org/myorg/...`
*   **Goal:** Understand advanced logic and encapsulation.
*   **Pattern:** Object-Oriented Groovy. This is where complex data processing, API calls, or heavy logic should live to keep the `vars/` scripts clean.

````
