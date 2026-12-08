<script setup lang="ts">
import { ref, computed } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import { User, Lock, Bell, SwitchButton } from '@element-plus/icons-vue'
import { useUserStore } from '@/stores/user'
import { AuthAPI } from '@/api/auth'

const router = useRouter()
const userStore = useUserStore()
const dropdownVisible = ref(false)

const avatarUrl = computed(() => {
  return userStore.userAvatar
})

const userName = computed(() => {
  return userStore.userName
})

const userGrade = computed(() => {
  const department = userStore.profile?.department || '教育工作者'
  const specialty = userStore.profile?.specialty ? ' · ' + userStore.profile.specialty : ''
  return department + specialty
})

const handleLogout = async () => {
  try {
    await AuthAPI.logout()
    ElMessage.success('已安全退出')
  } catch(e) {
    // 忽略异常，强制前端退出
  } finally {
    userStore.logout()
    router.push('/login')
  }
}

const handleCommand = (command: string) => {
  if (command === 'logout') {
    handleLogout()
  } else if (command === 'profile') {
    router.push('/profile')
  } else if (command === 'security') {
    ElMessage.info('安全设置功能开发中')
  } else if (command === 'message') {
    ElMessage.info('帮助中心功能开发中')
  }
}
</script>

<template>
  <el-dropdown
    trigger="click"
    placement="bottom-end"
    @command="handleCommand"
    @visible-change="dropdownVisible = $event"
  >
    <div class="user-avatar-wrapper" :class="{ active: dropdownVisible }">
      <el-avatar :size="36" :src="avatarUrl" class="user-avatar" />
      <span class="avatar-name">{{ userName }}</span>
      <span class="dropdown-arrow" :class="{ rotated: dropdownVisible }">▼</span>
    </div>
    <template #dropdown>
      <div class="dropdown-header">
        <el-avatar :size="48" :src="avatarUrl" class="dropdown-avatar" />
        <div class="dropdown-user-info">
          <div class="dropdown-user-name">{{ userName }}</div>
          <div class="dropdown-user-grade">{{ userGrade }}</div>
        </div>
      </div>
      <el-dropdown-menu>
        <el-dropdown-item command="profile">
          <el-icon class="item-icon"><User /></el-icon>
          <span>个人信息</span>
        </el-dropdown-item>
        <el-dropdown-item command="security">
          <el-icon class="item-icon"><Lock /></el-icon>
          <span>安全设置</span>
        </el-dropdown-item>
        <el-dropdown-item command="message">
          <el-icon class="item-icon"><Bell /></el-icon>
          <span>帮助中心</span>
        </el-dropdown-item>
        <el-dropdown-item divided command="logout" class="logout-item">
          <el-icon class="item-icon"><SwitchButton /></el-icon>
          <span>退出登录</span>
        </el-dropdown-item>
      </el-dropdown-menu>
    </template>
  </el-dropdown>
</template>

<style scoped>
.user-avatar-wrapper {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 4px 12px 4px 5px;
  background: rgba(255, 255, 255, 0.05);
  border: 1px solid rgba(255, 255, 255, 0.12);
  border-radius: 40px;
  cursor: pointer;
  transition: all 0.2s;
}

.user-avatar-wrapper:hover {
  background: rgba(255, 255, 255, 0.09);
  border-color: rgba(255, 77, 45, 0.7);
}

.user-avatar-wrapper.active {
  background: rgba(255, 77, 45, 0.16);
  border-color: #ff4d2d;
}

.user-avatar {
  border: 1.5px solid #ff4d2d;
}

.avatar-name {
  width: 65px;
  font-size: 13.5px;
  font-weight: 600;
  color: #f5f3ee;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.dropdown-arrow {
  font-size: 11px;
  color: #9ba6b7;
  transition: transform 0.2s;
}

.dropdown-arrow.rotated {
  transform: rotate(180deg);
}

.dropdown-header {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 16px;
  background: #f7f4ed;
  border-bottom: 1px solid rgba(20, 24, 31, 0.08);
  margin: -8px -8px 8px -8px;
}

.dropdown-avatar {
  border: 2px solid #ff4d2d;
}

.dropdown-user-info {
  flex: 1;
  min-width: 0;
}

.dropdown-user-name {
  font-weight: 700;
  color: #14181f;
  margin-bottom: 4px;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.dropdown-user-grade {
  font-size: 12px;
  color: #5b6472;
}

.item-icon {
  margin-right: 8px;
  font-size: 16px;
}

.logout-item {
  color: #ff4d2d !important;
}

.logout-item:hover {
  background: #fff2ee !important;
}
</style>
