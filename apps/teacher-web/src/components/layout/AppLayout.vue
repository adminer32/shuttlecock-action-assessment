<script setup lang="ts">
import { onMounted } from 'vue'
import Sidebar from './Sidebar.vue'
import Header from './Header.vue'
import MainContent from './MainContent.vue'
import { useUserStore } from '@/stores/user'

const userStore = useUserStore()

onMounted(async () => {
  if (userStore.token) {
    // 全局并行拉取基本账号和个人档案
    await Promise.all([
      userStore.fetchUserInfo(),
      userStore.fetchMyProfile()
    ])
  }
})
</script>

<template>
  <el-container class="app-layout">
    <Sidebar />
    
    <el-container class="main-container">
      <div class="bg-decoration"></div>
      
      <Header />
      <MainContent />
    </el-container>
  </el-container>
</template>

<style scoped>
.app-layout {
  height: 100vh;
  width: 100%;
  background-color: #f3efe6;
}

.main-container {
  display: flex;
  flex-direction: column;
  flex: 1;
  overflow: hidden;
  background-color: #f3efe6;
  position: relative;
}

.bg-decoration {
  position: absolute;
  top: 0;
  right: 0;
  width: 560px;
  height: 360px;
  background: radial-gradient(circle, rgba(255, 77, 45, 0.08) 0%, transparent 72%);
  border-radius: 50%;
  filter: blur(60px);
  pointer-events: none;
}
</style>
