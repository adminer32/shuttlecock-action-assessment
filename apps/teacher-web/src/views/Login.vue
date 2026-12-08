<template>
  <div class="auth-stage">
    <div class="court-grid" aria-hidden="true"></div>
    <div class="ambient-glow" aria-hidden="true"></div>

    <div class="auth-card">
      <!-- 左侧：暗黑运动实验室品牌面板 -->
      <section class="brand-panel">
        <div class="brand-top">
          <div class="brand-identity">
            <img :src="logoImage" alt="凌空 · 毽影" class="brand-logo" />
            <span class="brand-cn">凌空 · 毽影</span>
          </div>
          <span class="badge-pill">教师端</span>
        </div>

        <div class="brand-visual" aria-hidden="true">
          <div class="visual-head">
            <span class="visual-label">
              <i class="live-dot"></i>
              CLASS TELEMETRY
            </span>
            <span class="visual-state">ONLINE</span>
          </div>
          <svg viewBox="0 0 320 128">
            <defs>
              <linearGradient id="teacherArc" x1="0%" y1="100%" x2="100%" y2="0%">
                <stop offset="0%" stop-color="#00e5a0" />
                <stop offset="55%" stop-color="#ff6b4a" />
                <stop offset="100%" stop-color="#ff4d2d" />
              </linearGradient>
            </defs>
            <line x1="16" y1="106" x2="304" y2="106" stroke="rgba(255,255,255,0.14)" />
            <line x1="16" y1="68" x2="304" y2="68" stroke="rgba(255,255,255,0.05)" />
            <line x1="160" y1="54" x2="160" y2="106" stroke="rgba(255,255,255,0.22)" stroke-dasharray="4 3" />
            <path class="arc-flow" d="M 32 104 Q 154 8 286 84" fill="none" stroke="url(#teacherArc)" stroke-width="2.5" stroke-dasharray="6 4" />
            <circle cx="32" cy="104" r="4" fill="#00e5a0" />
            <circle cx="212" cy="58" r="5" fill="#ff4d2d" />
            <text x="166" y="102" fill="rgba(255,255,255,0.35)" font-size="9" font-family="monospace">NET 1.60M</text>
          </svg>
        </div>

        <div class="capability-grid">
          <div class="cap-chip"><i class="dot-v"></i>课堂视频分析</div>
          <div class="cap-chip"><i class="dot-j"></i>学情多维看板</div>
          <div class="cap-chip"><i class="dot-j"></i>AI 训练计划</div>
          <div class="cap-chip"><i class="dot-v"></i>作业在线批改</div>
        </div>

        <div class="brand-footer">
          <span class="footer-tagline">教学管理与学情分析工作台</span>
          <span class="footer-code">v2.0</span>
        </div>
      </section>

      <!-- 右侧：暖白高对比表单面板 -->
      <section class="form-panel">
        <div class="form-head">
          <span class="role-kicker">FACULTY SIGN IN</span>
          <h1>教师登录</h1>
          <p>与你共勉，老师 — 登录后进入班级教学管理中心</p>
        </div>

        <el-form
          ref="loginFormRef"
          :model="loginFormData"
          :rules="loginRules"
          id="login-form"
          @keyup.enter="handleLogin"
        >
          <el-form-item prop="username">
            <el-input
              class="input-box"
              id="login-username"
              v-model="loginFormData.username"
              placeholder="用户名 / 工号"
              size="large"
              clearable
            >
              <template #prefix>
                <img :src="passportImage" alt="用户名" class="input-icon" />
              </template>
            </el-input>
          </el-form-item>

          <el-form-item prop="password">
            <el-input
              class="input-box"
              id="login-password"
              v-model="loginFormData.password"
              type="password"
              placeholder="密码"
              size="large"
              show-password
            >
              <template #prefix>
                <img :src="lockImage" alt="密码" class="input-icon" />
              </template>
            </el-input>
          </el-form-item>

          <div class="form-meta-row">
            <div class="remember-checks">
              <el-checkbox v-model="loginFormData.remember">记住我</el-checkbox>
              <el-checkbox v-model="loginFormData.autoLogin">自动登录</el-checkbox>
            </div>
            <router-link to="/forgot-password" class="forgot-link">忘记密码？</router-link>
          </div>

          <el-form-item>
            <el-button
              type="primary"
              class="login-btn"
              size="large"
              :loading="isLoading"
              @click="handleLogin"
            >
              进入教师工作台 →
            </el-button>
          </el-form-item>
        </el-form>
      </section>
    </div>

    <!-- 安全验证弹窗 -->
    <el-dialog
      v-model="isCaptchaVisible"
      title="安全验证"
      width="400px"
      append-to-body
      :close-on-click-modal="false"
      destroy-on-close
    >
      <div class="captcha-dialog-content">
        <p class="captcha-tip">请完成下方验证以继续登录</p>
        <TurnstileCaptcha
          ref="captchaRef"
          @verify="onCaptchaVerify"
          @error="onCaptchaError"
        />
      </div>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage, type FormInstance, type FormRules } from 'element-plus'
import { loginApi, type LoginRequestDTO } from '@/api/auth/loginApi'
import LocalStorageUtil from '@/utils/LocalStorageUtil'
import { SystemConstant } from '@/constants/SystemConstant'
import { useUserStore } from '@/stores/user'
import lockImage from '@/assets/images/lock.svg'
import passportImage from '@/assets/images/passport.svg'
import logoImage from '@/assets/images/logo.png'
import TurnstileCaptcha from '@/components/captcha/TurnstileCaptcha.vue'

const router = useRouter()
const userStore = useUserStore()
const loginFormRef = ref<FormInstance>()
const isLoading = ref(false)

const isCaptchaVisible = ref(false)
const captchaRef = ref<any>(null)
const captchaToken = ref('')

const loginFormData = reactive({
  username: '',
  password: '',
  remember: false,
  autoLogin: false,
})

const loginRules = reactive<FormRules>({
  username: [{ required: true, message: '用户名不能为空', trigger: 'blur' }],
  password: [{ required: true, message: '密码不能为空', trigger: 'blur' }],
})

const onCaptchaVerify = (token: string) => {
  captchaToken.value = token
  setTimeout(() => {
    isCaptchaVisible.value = false
    doLogin()
  }, 800)
}

const onCaptchaError = () => {
  ElMessage.error('安全验证服务连接失败，请检查网络')
}

const doLogin = async () => {
  isLoading.value = true
  try {
    const loginData: LoginRequestDTO = {
      username: loginFormData.username,
      password: loginFormData.password,
      turnstileToken: captchaToken.value
    }
    const res = await loginApi(loginData)

    const isSuccess = res.status === 'success' || (res as any).httpCode === 200 || res.code === 200

    if (isSuccess) {
      ElMessage.success('登录成功！')

      const token = res.data || res
      userStore.setToken(token as string)

      if (loginFormData.remember) {
        LocalStorageUtil.set(SystemConstant.RememberMe, 'RememberMe')
      } else {
        LocalStorageUtil.remove(SystemConstant.RememberMe)
      }

      if (loginFormData.autoLogin) {
        LocalStorageUtil.set(SystemConstant.AutoLogin, 'AutoLogin')
      } else {
        LocalStorageUtil.remove(SystemConstant.AutoLogin)
      }

      router.replace({ name: 'Home' }).catch(() => {})
    } else {
      if (res.message === 'NEED_CAPTCHA') {
        isCaptchaVisible.value = true
      } else {
        ElMessage.error(res.message || '登录失败')
        captchaRef.value?.reset()
      }
    }
  } catch (error: any) {
    if (error.response?.data?.message === 'NEED_CAPTCHA' || error.message?.includes('NEED_CAPTCHA') || (error.response?.data?.status === 'error' && error.response?.data?.message === 'NEED_CAPTCHA')) {
      isCaptchaVisible.value = true
    } else if (error.message === 'NEED_CAPTCHA' || error === 'NEED_CAPTCHA') {
      isCaptchaVisible.value = true
    } else {
      console.error('登录异常', error)
      ElMessage.error('登录失败，请稍后重试')
      captchaRef.value?.reset()
    }
  } finally {
    isLoading.value = false
  }
}

const handleLogin = async () => {
  if (!loginFormRef.value) return

  await loginFormRef.value.validate(async (valid) => {
    if (valid) {
      captchaToken.value = ''
      doLogin()
    }
  })
}
</script>

<style scoped>
.auth-stage {
  position: relative;
  min-height: 100vh;
  width: 100%;
  background: #0b0f14;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 28px;
  overflow: hidden;
}

.court-grid {
  position: absolute;
  inset: 0;
  background-image:
    linear-gradient(rgba(255, 255, 255, 0.04) 1px, transparent 1px),
    linear-gradient(90deg, rgba(255, 255, 255, 0.04) 1px, transparent 1px);
  background-size: 48px 48px;
  pointer-events: none;
}

.ambient-glow {
  position: absolute;
  top: -160px;
  right: -120px;
  width: 640px;
  height: 640px;
  border-radius: 50%;
  background: radial-gradient(
    circle,
    rgba(255, 77, 45, 0.22) 0%,
    rgba(0, 229, 160, 0.06) 50%,
    transparent 72%
  );
  pointer-events: none;
}

.auth-card {
  position: relative;
  z-index: 2;
  width: 100%;
  max-width: 940px;
  min-height: 550px;
  border-radius: 24px;
  overflow: hidden;
  display: grid;
  grid-template-columns: minmax(0, 1.05fr) minmax(0, 0.95fr);
  border: 1px solid rgba(255, 255, 255, 0.12);
  box-shadow: 0 32px 80px rgba(0, 0, 0, 0.55);
}

.brand-panel {
  background: linear-gradient(160deg, #141b24 0%, #0b0f14 100%);
  color: #f5f3ee;
  padding: 38px 36px;
  display: flex;
  flex-direction: column;
  justify-content: space-between;
  gap: 24px;
  border-right: 1px solid rgba(255, 255, 255, 0.08);
}

.brand-top {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
}

.brand-identity {
  display: flex;
  align-items: center;
  gap: 12px;
}

.brand-logo {
  width: 40px;
  height: 40px;
  border-radius: 10px;
  background: #ffffff;
  padding: 3px;
}

.brand-cn {
  font-size: 20px;
  font-weight: 800;
  color: #f5f3ee;
  letter-spacing: 0.04em;
}

.live-dot {
  width: 7px;
  height: 7px;
  border-radius: 50%;
  background: #00e5a0;
  box-shadow: 0 0 8px #00e5a0;
  display: inline-block;
}

.brand-visual {
  border-radius: 16px;
  background: #0a0e14;
  border: 1px solid rgba(255, 255, 255, 0.08);
  padding: 16px 14px 10px;
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.visual-head {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 0 4px;
}

.visual-label {
  display: inline-flex;
  align-items: center;
  gap: 8px;
  font-family: ui-monospace, monospace;
  font-size: 11px;
  letter-spacing: 0.1em;
  color: #9ba6b7;
}

.visual-state {
  font-family: ui-monospace, monospace;
  font-size: 11px;
  font-weight: 700;
  letter-spacing: 0.1em;
  color: #00e5a0;
}

.brand-visual svg {
  width: 100%;
  height: auto;
  display: block;
}

.arc-flow {
  animation: arcDash 1.8s linear infinite;
}

@keyframes arcDash {
  from {
    stroke-dashoffset: 20;
  }
  to {
    stroke-dashoffset: 0;
  }
}

.capability-grid {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 10px;
}

.cap-chip {
  display: flex;
  align-items: center;
  gap: 9px;
  padding: 11px 13px;
  border-radius: 10px;
  background: rgba(255, 255, 255, 0.035);
  border: 1px solid rgba(255, 255, 255, 0.08);
  font-size: 13px;
  font-weight: 600;
  color: #d6dde8;
}

.dot-v,
.dot-j {
  width: 6px;
  height: 6px;
  border-radius: 50%;
  flex-shrink: 0;
}

.dot-v {
  background: #ff4d2d;
}

.dot-j {
  background: #00e5a0;
}

.brand-footer {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding-top: 16px;
  border-top: 1px solid rgba(255, 255, 255, 0.08);
  font-size: 13px;
  color: #8f9bad;
}

.footer-code {
  font-family: ui-monospace, monospace;
  font-size: 11.5px;
  color: #6f7a8b;
}

.badge-pill {
  padding: 4px 10px;
  border-radius: 6px;
  background: rgba(255, 77, 45, 0.16);
  border: 1px solid rgba(255, 77, 45, 0.35);
  color: #ff795e;
  font-size: 12px;
  font-weight: 700;
  letter-spacing: 0.04em;
}

.form-panel {
  background: #f7f4ed;
  padding: 44px 38px;
  display: flex;
  flex-direction: column;
  justify-content: center;
  gap: 24px;
}

.form-head .role-kicker {
  display: inline-block;
  font-family: ui-monospace, monospace;
  font-size: 11px;
  font-weight: 700;
  letter-spacing: 0.14em;
  color: #ff4d2d;
  margin-bottom: 8px;
}

.form-head h1 {
  margin: 0 0 6px;
  font-size: 28px;
  font-weight: 800;
  color: #14181f;
}

.form-head p {
  margin: 0;
  font-size: 13.5px;
  color: #667080;
}

.input-box {
  width: 100%;
}

.input-box :deep(.el-input__wrapper) {
  height: 46px;
  border-radius: 10px;
  background: #ffffff;
  box-shadow: 0 0 0 1.5px rgba(20, 24, 31, 0.14) inset;
}

.input-box :deep(.el-input__wrapper.is-focus) {
  box-shadow: 0 0 0 1.5px #ff4d2d inset, 0 0 0 3px rgba(255, 77, 45, 0.14);
}

.input-icon {
  width: 17px;
  height: 17px;
  opacity: 0.55;
}

.form-meta-row {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 22px;
}

.remember-checks {
  display: flex;
  align-items: center;
  gap: 14px;
}

.forgot-link {
  font-size: 13px;
  color: #5b6472;
  text-decoration: none;
}

.forgot-link:hover {
  color: #ff4d2d;
  text-decoration: underline;
}

.login-btn {
  width: 100%;
  height: 48px;
  background-color: #ff4d2d;
  border-color: #ff4d2d;
  border-radius: 10px;
  font-size: 15px;
  font-weight: 700;
  box-shadow: 0 10px 24px rgba(255, 77, 45, 0.28);
}

.login-btn:hover {
  background-color: #ff6042;
  border-color: #ff6042;
}

.captcha-dialog-content {
  text-align: center;
  padding: 10px 0;
}

.captcha-tip {
  margin-bottom: 20px;
  color: #606266;
  font-size: 14px;
}

@media (max-width: 820px) {
  .auth-stage {
    padding: 16px;
  }

  .auth-card {
    grid-template-columns: 1fr;
  }

  .brand-panel {
    padding: 28px 24px;
    border-right: none;
    border-bottom: 1px solid rgba(255, 255, 255, 0.08);
  }

  .brand-visual {
    display: none;
  }

  .form-panel {
    padding: 28px 24px;
  }
}
</style>
