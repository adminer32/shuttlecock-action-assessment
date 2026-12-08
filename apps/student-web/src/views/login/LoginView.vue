<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { useUserStore } from '@/stores/userStore'
import { sha512 } from 'js-sha512'

const router = useRouter()
const userStore = useUserStore()

const API_BASE = ''

const isLoginMode = ref(true)
const isLoading = ref(false)

const loginForm = ref({
  username: '',
  password: ''
})

const registerForm = ref({
  username: '',
  email: '',
  password: ''
})

const rememberMe = ref(false)
const autoLogin = ref(false)

const switchToRegister = () => {
  isLoginMode.value = false
}

const switchToLogin = () => {
  isLoginMode.value = true
}

declare global {
  interface Window {
    showNotice: (message: string, type: string, duration?: number) => void
  }
}

const showNotice = (message: string, type: string) => {
  if (window.showNotice) {
    window.showNotice(message, type)
  } else {
    alert(message)
  }
}

const sha512Hash = (str: string): string => {
  return sha512.create().update(str).hex()
}

const doPost = async (url: string, payload: any) => {
  try {
    const rsp = await fetch(url, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json'
      },
      body: JSON.stringify(payload)
    })
    if (rsp.status >= 500) return null
    return await rsp.json()
  } catch (error) {
    console.error('请求失败', error)
    return null
  }
}

async function startChallenge(): Promise<string | null> {
  return 'test-token'
}

const doLogin = async (username: string, password: string, captcha: string) => {
  isLoading.value = true
  try {
    const data = await doPost(`${API_BASE}/api/v0/student/auth/token`, {
      username,
      password,
      captcha
    })

    if (data && data.success) {
      showNotice('登录成功', 'success')
      localStorage.setItem('access_token', data.access_token || '')
      localStorage.setItem('refresh_token', data.refresh_token || '')
      localStorage.setItem('rememberMe', JSON.stringify(rememberMe.value))

      if (rememberMe.value) {
        localStorage.setItem('savedUsername', username)
        localStorage.setItem('savedPassword', password)
      }

      userStore.myInfo.name = username
      userStore.myInfo.username = username

      setTimeout(() => {
        router.push('/home')
      }, 600)
    } else {
      showNotice(data?.message || '登录失败', 'error')
    }
  } catch (error) {
    showNotice('登录失败，请检查网络连接', 'error')
  } finally {
    isLoading.value = false
  }
}

const doRegister = async (username: string, password: string, email: string, captcha: string) => {
  isLoading.value = true
  try {
    const data = await doPost(`${API_BASE}/api/v0/student/auth/vtoken`, {
      username,
      password,
      email,
      captcha
    })

    if (data && data.success) {
      showNotice(data.message || '注册成功，可直接登录', 'success')
      loginForm.value.username = username
      setTimeout(() => {
        switchToLogin()
      }, 900)
    } else {
      showNotice(data?.message || '注册失败', 'error')
    }
  } catch (error) {
    showNotice('注册失败，请检查网络连接', 'error')
  } finally {
    isLoading.value = false
  }
}

const handleLoginSubmit = async () => {
  if (!loginForm.value.username || !loginForm.value.password) {
    showNotice('请输入用户名和密码', 'error')
    return
  }
  const captcha = await startChallenge()
  if (!captcha) return

  const hashedPassword = loginForm.value.password.length === 128
    ? loginForm.value.password
    : sha512Hash(loginForm.value.password)
  doLogin(loginForm.value.username, hashedPassword, captcha)
}

const handleRegisterSubmit = async () => {
  if (!registerForm.value.username || !registerForm.value.email || !registerForm.value.password) {
    showNotice('请输入用户名、邮箱和密码', 'error')
    return
  }
  const captcha = await startChallenge()
  if (!captcha) return

  const hashedPassword = registerForm.value.password.length === 128
    ? registerForm.value.password
    : sha512Hash(registerForm.value.password)
  doRegister(registerForm.value.username, hashedPassword, registerForm.value.email, captcha)
}

onMounted(() => {
  const savedRememberMe = localStorage.getItem('rememberMe')
  if (savedRememberMe) {
    rememberMe.value = JSON.parse(savedRememberMe)
  }

  if (rememberMe.value) {
    loginForm.value.username = localStorage.getItem('savedUsername') || ''
    loginForm.value.password = localStorage.getItem('savedPassword') || ''
  }
})
</script>

<template>
  <div class="auth-stage">
    <div class="court-grid" aria-hidden="true"></div>
    <div class="ambient-glow" aria-hidden="true"></div>

    <div class="auth-card">
      <!-- 左侧：暗黑运动实验室品牌面板 -->
      <section class="brand-panel">
        <div class="brand-top">
          <div class="brand-identity">
            <img src="/favicon.png" alt="凌空 · 毽影" class="brand-logo" />
            <span class="brand-cn">凌空 · 毽影</span>
          </div>
          <span class="role-badge">学生端</span>
        </div>

        <div class="brand-visual" aria-hidden="true">
          <div class="visual-head">
            <span class="visual-label">
              <i class="live-dot"></i>
              TRAJECTORY · 68°
            </span>
            <span class="visual-state">READY</span>
          </div>
          <svg viewBox="0 0 320 128">
            <defs>
              <linearGradient id="loginArc" x1="0%" y1="100%" x2="100%" y2="0%">
                <stop offset="0%" stop-color="#00e5a0" />
                <stop offset="55%" stop-color="#ff6b4a" />
                <stop offset="100%" stop-color="#ff4d2d" />
              </linearGradient>
            </defs>
            <line x1="16" y1="106" x2="304" y2="106" stroke="rgba(255,255,255,0.14)" />
            <line x1="16" y1="68" x2="304" y2="68" stroke="rgba(255,255,255,0.05)" />
            <line x1="160" y1="54" x2="160" y2="106" stroke="rgba(255,255,255,0.22)" stroke-dasharray="4 3" />
            <path class="arc-flow" d="M 32 104 Q 154 8 286 84" fill="none" stroke="url(#loginArc)" stroke-width="2.5" stroke-dasharray="6 4" />
            <circle cx="32" cy="104" r="4" fill="#00e5a0" />
            <circle cx="212" cy="58" r="5" fill="#ff4d2d" />
            <text x="166" y="102" fill="rgba(255,255,255,0.35)" font-size="9" font-family="monospace">NET 1.60M</text>
          </svg>
        </div>

        <div class="capability-grid">
          <div class="cap-chip"><i class="dot-v"></i>智慧课堂回放</div>
          <div class="cap-chip"><i class="dot-j"></i>3D 大师示范</div>
          <div class="cap-chip"><i class="dot-j"></i>AI 动作评分</div>
          <div class="cap-chip"><i class="dot-v"></i>个人运动档案</div>
        </div>

        <div class="brand-footer">
          <span>{{ isLoginMode ? '还没有学生账号？' : '已经有学生账号？' }}</span>
          <button type="button" class="switch-pill" @click="isLoginMode ? switchToRegister() : switchToLogin()">
            {{ isLoginMode ? '立即注册 →' : '返回登录 →' }}
          </button>
        </div>
      </section>

      <!-- 右侧：暖白高对比表单面板 -->
      <section class="form-panel">
        <div class="mode-tabs" role="tablist">
          <button
            type="button"
            role="tab"
            :aria-selected="isLoginMode"
            class="mode-tab"
            :class="{ active: isLoginMode }"
            @click="switchToLogin"
          >
            学生登录
          </button>
          <button
            type="button"
            role="tab"
            :aria-selected="!isLoginMode"
            class="mode-tab"
            :class="{ active: !isLoginMode }"
            @click="switchToRegister"
          >
            注册账号
          </button>
        </div>

        <!-- 登录表单 -->
        <form v-if="isLoginMode" class="auth-form" @submit.prevent="handleLoginSubmit">
          <div class="form-head">
            <h2>欢迎回来，同学</h2>
            <p>输入账号密码进入「凌空 · 毽影」训练工作台</p>
          </div>

          <label class="field-group">
            <span>用户名</span>
            <div class="input-wrap">
              <img src="/static/images/passport.svg" alt="" class="field-icon" />
              <input
                v-model="loginForm.username"
                name="username"
                type="text"
                placeholder="请输入用户名（如 student01）"
                required
              />
            </div>
          </label>

          <label class="field-group">
            <span>密码</span>
            <div class="input-wrap">
              <img src="/static/images/lock.svg" alt="" class="field-icon" />
              <input
                v-model="loginForm.password"
                name="password"
                type="password"
                placeholder="请输入密码"
                required
              />
            </div>
          </label>

          <div class="form-options">
            <label class="check-item">
              <input v-model="rememberMe" type="checkbox" />
              <span>记住我</span>
            </label>
            <label class="check-item">
              <input v-model="autoLogin" type="checkbox" />
              <span>自动登录</span>
            </label>
          </div>

          <button type="submit" class="submit-btn" :disabled="isLoading">
            {{ isLoading ? '登录中...' : '进入训练平台 →' }}
          </button>
        </form>

        <!-- 注册表单 -->
        <form v-else class="auth-form" @submit.prevent="handleRegisterSubmit">
          <div class="form-head">
            <h2>创建学生账号</h2>
            <p>注册完成后自动激活，立即可进入平台体验</p>
          </div>

          <label class="field-group">
            <span>用户名</span>
            <div class="input-wrap">
              <img src="/static/images/passport.svg" alt="" class="field-icon" />
              <input
                v-model="registerForm.username"
                name="username"
                type="text"
                placeholder="6-12 位字母或数字"
                required
              />
            </div>
          </label>

          <label class="field-group">
            <span>电子邮箱</span>
            <div class="input-wrap">
              <img src="/static/images/envelope.svg" alt="" class="field-icon" />
              <input
                v-model="registerForm.email"
                name="email"
                type="email"
                placeholder="name@example.com"
                required
              />
            </div>
          </label>

          <label class="field-group">
            <span>密码</span>
            <div class="input-wrap">
              <img src="/static/images/lock.svg" alt="" class="field-icon" />
              <input
                v-model="registerForm.password"
                name="password"
                type="password"
                placeholder="请设置登录密码"
                required
              />
            </div>
          </label>

          <button type="submit" class="submit-btn" :disabled="isLoading">
            {{ isLoading ? '注册中...' : '完成注册 →' }}
          </button>
        </form>
      </section>
    </div>
  </div>
</template>

<style scoped lang="scss">
.auth-stage {
  position: relative;
  min-height: 100vh;
  width: 100vw;
  background: #0b0f14;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 28px;
  overflow: hidden;
  font-family:
    'PingFang SC', 'HarmonyOS Sans SC', 'Microsoft YaHei', 'Noto Sans SC',
    system-ui, sans-serif;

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
    min-height: 560px;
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

    .brand-top {
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 12px;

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

      .role-badge {
        padding: 4px 10px;
        border-radius: 6px;
        background: rgba(255, 77, 45, 0.16);
        border: 1px solid rgba(255, 77, 45, 0.35);
        color: #ff795e;
        font-size: 12px;
        font-weight: 700;
        letter-spacing: 0.04em;
      }
    }

    .brand-visual {
      border-radius: 16px;
      background: #0a0e14;
      border: 1px solid rgba(255, 255, 255, 0.08);
      padding: 16px 14px 10px;
      display: flex;
      flex-direction: column;
      gap: 10px;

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

        .live-dot {
          width: 7px;
          height: 7px;
          border-radius: 50%;
          background: #00e5a0;
          box-shadow: 0 0 8px #00e5a0;
          display: inline-block;
        }
      }

      .visual-state {
        font-family: ui-monospace, monospace;
        font-size: 11px;
        font-weight: 700;
        letter-spacing: 0.1em;
        color: #00e5a0;
      }

      svg {
        width: 100%;
        height: auto;
        display: block;

        .arc-flow {
          animation: loginArcDash 1.8s linear infinite;
        }
      }
    }

    .capability-grid {
      display: grid;
      grid-template-columns: repeat(2, minmax(0, 1fr));
      gap: 10px;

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
      }
    }

    .brand-footer {
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 12px;
      padding-top: 16px;
      border-top: 1px solid rgba(255, 255, 255, 0.08);
      font-size: 13px;
      color: #8f9bad;

      .switch-pill {
        padding: 8px 16px;
        border-radius: 999px;
        border: 1px solid rgba(255, 77, 45, 0.6);
        background: rgba(255, 77, 45, 0.12);
        color: #ff795e;
        font-size: 13px;
        font-weight: 600;
        cursor: pointer;
        transition: all 0.2s ease;

        &:hover {
          background: #ff4d2d;
          border-color: #ff4d2d;
          color: #ffffff;
        }
      }
    }
  }

  .form-panel {
    background: #f7f4ed;
    padding: 38px 36px;
    display: flex;
    flex-direction: column;
    justify-content: center;
    gap: 24px;

    .mode-tabs {
      display: grid;
      grid-template-columns: repeat(2, 1fr);
      gap: 6px;
      padding: 4px;
      border-radius: 12px;
      background: #ebe6db;

      .mode-tab {
        padding: 10px 12px;
        border: none;
        border-radius: 9px;
        background: transparent;
        color: #5b6472;
        font-size: 14px;
        font-weight: 700;
        cursor: pointer;
        transition: all 0.2s ease;

        &.active {
          background: #14181f;
          color: #ffffff;
        }
      }
    }

    .auth-form {
      display: flex;
      flex-direction: column;
      gap: 18px;
    }

    .form-head {
      h2 {
        margin: 0 0 6px;
        font-size: 24px;
        font-weight: 800;
        color: #14181f;
      }

      p {
        margin: 0;
        font-size: 13.5px;
        color: #667080;
      }
    }

    .field-group {
      display: flex;
      flex-direction: column;
      gap: 7px;

      span {
        font-size: 13px;
        font-weight: 600;
        color: #2b3340;
      }

      .input-wrap {
        position: relative;
        display: flex;
        align-items: center;

        .field-icon {
          position: absolute;
          left: 14px;
          width: 17px;
          height: 17px;
          opacity: 0.55;
        }

        input {
          width: 100%;
          height: 46px;
          padding: 0 14px 0 42px;
          border-radius: 10px;
          border: 1.5px solid rgba(20, 24, 31, 0.14);
          background: #ffffff;
          color: #14181f;
          font-size: 14.5px;
          outline: none;
          transition: border-color 0.2s ease, box-shadow 0.2s ease;

          &:focus {
            border-color: #ff4d2d;
            box-shadow: 0 0 0 3px rgba(255, 77, 45, 0.14);
          }
        }
      }
    }

    .form-options {
      display: flex;
      justify-content: space-between;
      align-items: center;

      .check-item {
        display: inline-flex;
        align-items: center;
        gap: 7px;
        font-size: 13.5px;
        color: #495362;
        cursor: pointer;

        input {
          width: 15px;
          height: 15px;
          accent-color: #ff4d2d;
        }
      }
    }

    .submit-btn {
      margin-top: 6px;
      height: 48px;
      border: none;
      border-radius: 10px;
      background: #ff4d2d;
      color: #ffffff;
      font-size: 15px;
      font-weight: 700;
      cursor: pointer;
      transition: all 0.2s ease;
      box-shadow: 0 10px 24px rgba(255, 77, 45, 0.28);

      &:hover:not(:disabled) {
        background: #ff6042;
        transform: translateY(-1px);
        box-shadow: 0 14px 30px rgba(255, 77, 45, 0.38);
      }

      &:disabled {
        opacity: 0.65;
        cursor: not-allowed;
      }
    }
  }
}

@keyframes loginArcDash {
  from {
    stroke-dashoffset: 20;
  }
  to {
    stroke-dashoffset: 0;
  }
}

@media (max-width: 820px) {
  .auth-stage {
    padding: 16px;

    .auth-card {
      grid-template-columns: 1fr;
    }

    .brand-panel {
      padding: 28px 24px;
      border-right: none;
      border-bottom: 1px solid rgba(255, 255, 255, 0.08);

      .brand-visual {
        display: none;
      }
    }

    .form-panel {
      padding: 28px 24px;
    }
  }
}
</style>
