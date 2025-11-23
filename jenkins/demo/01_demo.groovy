// env.CI_SCIPTS_PATH = "${env.WORKSPACE}/tools/ci_tools.sh"
// def ci_scripts = "${env.WORKSPACE}/tools/"
def ci_scripts = "ci_scripts_value"
env.ci_scripts = ci_scripts

node("shadow01"){
    // 定义变量
    echo "WORKSPACE is ${env.WORKSPACE}"
    echo "ci_scripts is ${env.ci_scripts}"

    ws("${env.WORKSPACE}") {
        echo "当前工作空间: ${WORKSPACE}"
        sh 'pwd; mkdir -p tools; ls -l'
        deleteDir()
        sh 'pwd; ls -l'
    }

    sh "mkdir -p tools/demo; ls -l"

    try {
        // 阶段 1: 准备
        stage('清理工作区测试') {
            echo "当前工作空间: ${WORKSPACE}"
            sh 'ls -l ${WORKSPACE}'
            // 清理工作空间（可选）
            deleteDir()
            sh 'ls -l ${WORKSPACE}'
        }

        // 阶段 2: 检出代码
        stage('定义局部变量测试') {
            echo "ci_scripts is ${ci_scripts}"
            echo "env.ci_scripts is ${env.ci_scripts}"
            env.ci_scripts = "new ci_scripts value"
            echo 'env.ci_scripts is ${env.ci_scripts}'
        }

        // 阶段 3: 构建
        stage('Build') {
            echo '构建中...'
            sh '''
                echo "执行构建命令..."
                # 这里添加你的构建命令
            '''
        }

        // 阶段 4: 测试
        stage('Test') {
            echo '运行测试...'
            sh '''
                echo "执行测试命令..."
                # 这里添加你的测试命令
            '''
        }

        // 阶段 5: 部署
        stage('Deploy') {
            echo '部署中...'
            sh '''
                echo "执行部署命令..."
                # 这里添加你的部署命令
            '''
        }

        // 成功通知
        echo '构建成功！✅'
    } catch (Exception e) {
        // 失败处理
        echo '构建失败！❌'
        echo "错误信息: ${e.getMessage()}"
        throw e
    } finally {
        // 清理工作（无论成功失败都执行）
        echo '清理工作...'
    }
}
