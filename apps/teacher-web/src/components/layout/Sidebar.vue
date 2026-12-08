<script setup lang="ts">
import { computed, ref } from 'vue'
import { useRoute } from 'vue-router'
import { House, VideoPlay, Calendar, DataAnalysis, Document } from '@element-plus/icons-vue'

const route = useRoute()
const isFolded = ref(false)

const menuItems = [
  { index: '/home', icon: House, label: '首页' },
  { index: '/classroom', icon: VideoPlay, label: '课堂管理' },
  { index: '/learning', icon: Calendar, label: '学习管理' },
  { index: '/analysis', icon: DataAnalysis, label: '学情分析' },
  { index: '/homework', icon: Document, label: '作业管理' },
]

const isActive = (indexPath: string) => {
  if (indexPath === '/home') {
    return route.path === '/home'
  }
  return route.path.startsWith(indexPath)
}

const toggleFold = () => {
  isFolded.value = !isFolded.value
}
</script>

<template>
  <aside :class="['sidebar', { folded: isFolded }]">
    <div class="logo-area">
      <div class="logo-icon">
        <img src="@/assets/images/logo.png" alt="凌空 · 毽影" />
      </div>
      <h2 v-show="!isFolded">凌空 · 毽影</h2>
      <span v-show="!isFolded" class="badge">教师端</span>
    </div>

    <nav class="side-nav">
      <ul>
        <li
          v-for="item in menuItems"
          :key="item.index"
          :class="['nav-item', { active: isActive(item.index) }]"
          @click="$router.push(item.index)"
        >
          <div class="nav-content">
            <span class="nav-icon">
              <el-icon :size="24"><component :is="item.icon" /></el-icon>
            </span>
            <span v-show="!isFolded" class="nav-text">{{ item.label }}</span>
          </div>
        </li>
      </ul>
    </nav>

    <div class="stretch-btn" @click="toggleFold">
      <span :class="['stretch-icon', { rotated: isFolded }]">◀</span>
    </div>
  </aside>
</template>

<style scoped>
.sidebar {
  width: 260px;
  height: 100vh;
  display: flex;
  flex-direction: column;
  background: #0b0f14;
  border-right: 1px solid rgba(255, 255, 255, 0.08);
  position: relative;
  transition: width 0.35s ease;
  overflow: visible;
  z-index: 20;
}

.sidebar.folded {
  width: 80px;
}

.logo-area {
  display: flex;
  align-items: center;
  gap: 10px;
  height: 70px;
  padding: 0 18px;
  border-bottom: 1px solid rgba(255, 255, 255, 0.08);
}

.logo-icon {
  width: 36px;
  height: 36px;
  padding: 2px;
  background: #ffffff;
  border-radius: 10px;
  flex-shrink: 0;
  display: flex;
  align-items: center;
  justify-content: center;
}

.logo-icon img {
  width: 100%;
  height: 100%;
  object-fit: contain;
}

.logo-area h2 {
  font-size: 16.5px;
  font-weight: 800;
  color: #f5f3ee;
  margin: 0;
  white-space: nowrap;
  letter-spacing: 0.03em;
}

.badge {
  margin-left: auto;
  padding: 3px 8px;
  background: rgba(255, 77, 45, 0.16);
  border: 1px solid rgba(255, 77, 45, 0.35);
  color: #ff795e;
  font-size: 11px;
  border-radius: 6px;
  font-weight: 700;
  white-space: nowrap;
}

.side-nav {
  flex: 1;
  padding: 16px 10px;
}

.side-nav ul {
  list-style: none;
  padding: 0;
  margin: 0;
  display: flex;
  flex-direction: column;
  gap: 6px;
}

.nav-item {
  height: 50px;
  cursor: pointer;
  transition: all 0.2s ease;
}

.nav-content {
  display: flex;
  align-items: center;
  padding-left: 12px;
  height: 100%;
  border-left: 3px solid transparent;
  border-radius: 10px;
  color: #9ba6b7;
  transition: all 0.2s ease;
  gap: 12px;
}

.nav-content:hover {
  background-color: rgba(255, 255, 255, 0.05);
  color: #ffffff;
}

.nav-item.active .nav-content {
  border-left-color: #ff4d2d;
  color: #ffffff;
  font-weight: 700;
  background-color: rgba(255, 77, 45, 0.14);
}

.nav-item.active .nav-icon {
  color: #ff6042;
}

.nav-icon {
  display: flex;
  align-items: center;
  justify-content: center;
  width: 34px;
  height: 34px;
  flex-shrink: 0;
}

.nav-text {
  font-size: 14px;
  white-space: nowrap;
}

.stretch-btn {
  position: absolute;
  top: 50%;
  right: -16px;
  transform: translateY(-50%);
  width: 32px;
  height: 32px;
  background: #141b24;
  border: 1px solid rgba(255, 255, 255, 0.14);
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.28);
  transition: all 0.25s ease;
  z-index: 25;
  pointer-events: auto;
}

.stretch-btn:hover {
  border-color: #ff4d2d;
  background: #ff4d2d;
}

.stretch-btn:hover .stretch-icon {
  color: #ffffff;
}

.stretch-icon {
  color: #9ba6b7;
  font-size: 11px;
  transition: transform 0.3s ease, color 0.2s ease;
}

.stretch-icon.rotated {
  transform: rotate(180deg);
}

.sidebar.folded .stretch-btn {
  right: -16px;
}
</style>
