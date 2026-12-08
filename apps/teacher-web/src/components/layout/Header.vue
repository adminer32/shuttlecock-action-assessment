<script setup lang="ts">
import { ref, computed, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { Search } from '@element-plus/icons-vue'
import UserDropdown from './components/UserDropdown.vue'
import { useClassStore } from '@/stores/class'
import { storeToRefs } from 'pinia'

const route = useRoute()
const router = useRouter()
const searchKeyword = ref('')
const showClassSelector = ref(false)

const classStore = useClassStore()
const { classList, currentClass } = storeToRefs(classStore)

const pageTitle = computed(() => {
  const titleMap: Record<string, string> = {
    '/home': '首页',
    '/classroom': '课堂管理',
    '/learning': '学习管理',
    '/analysis': '学情分析',
    '/homework': '作业管理',
    '/profile': '个人信息'
  }
  return titleMap[route.path] || '首页'
})

const handleSearch = () => {
  if (searchKeyword.value.trim()) {
    console.log('搜索:', searchKeyword.value)
  }
}

const handleSelectClass = (classItem: typeof classList.value[0]) => {
  classStore.setCurrentClass(classItem)
  showClassSelector.value = false
}

onMounted(async () => {
  await classStore.fetchClassList()
  const firstClass = classList.value[0]
  if (firstClass && !currentClass.value) {
    classStore.setCurrentClass(firstClass)
  }
})
</script>

<template>
  <header class="main-header">
    <div class="header-left">
      <h1 class="page-title">{{ pageTitle }}</h1>
      <div class="class-selector-wrapper">
        <div 
          class="class-selector" 
          :class="{ active: showClassSelector }"
          @click="showClassSelector = !showClassSelector"
        >
          <span class="class-name">{{ currentClass?.name || '暂无班级' }}</span>
          <span class="selector-arrow" :class="{ rotated: showClassSelector }">▼</span>
        </div>
        <div v-if="showClassSelector" class="class-dropdown">
          <template v-if="classList.length > 0">
            <div 
              v-for="item in classList" 
              :key="item.id" 
              class="class-item"
              :class="{ selected: item.id === currentClass?.id }"
              @click="handleSelectClass(item)"
            >
              <span class="item-name">{{ item.name }}</span>
              <span class="item-count">{{ item.studentCount }}人</span>
            </div>
          </template>
          <div v-else class="empty-dropdown">暂无班级</div>
        </div>
      </div>
    </div>
    
    <div class="header-center">
      <el-input
        v-model="searchKeyword"
        placeholder="搜索学生、课程、作业..."
        :prefix-icon="Search"
        class="global-search"
        clearable
        @keyup.enter="handleSearch"
      />
    </div>
    
    <div class="header-right">
      <UserDropdown />
    </div>
  </header>
  
  <div 
    v-if="showClassSelector" 
    class="dropdown-overlay" 
    @click="showClassSelector = false"
  />
</template>

<style scoped>
.main-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  height: 70px;
  padding: 0 28px;
  background: #0e131a;
  border-bottom: 1px solid rgba(255, 255, 255, 0.08);
  gap: 24px;
  position: relative;
  z-index: 15;
}

.header-left {
  display: flex;
  align-items: center;
  gap: 20px;
  flex-shrink: 0;
  min-width: 240px;
}

.page-title {
  font-size: 1.3rem;
  font-weight: 800;
  color: #ffffff;
  margin: 0;
  white-space: nowrap;
  display: flex;
  align-items: center;
  gap: 10px;
}

.page-title::before {
  content: '';
  width: 8px;
  height: 8px;
  border-radius: 50%;
  background: #ff4d2d;
  box-shadow: 0 0 10px #ff4d2d;
}

.class-selector-wrapper {
  position: relative;
}

.class-selector {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 6px 12px;
  background: rgba(255, 255, 255, 0.05);
  border: 1px solid rgba(255, 255, 255, 0.12);
  border-radius: 8px;
  cursor: pointer;
  transition: all 0.2s;
}

.class-selector:hover {
  background: rgba(255, 255, 255, 0.09);
  border-color: rgba(255, 77, 45, 0.65);
}

.class-selector.active {
  background: rgba(255, 77, 45, 0.14);
  border-color: #ff4d2d;
}

.class-name {
  font-size: 13.5px;
  font-weight: 600;
  color: #f5f3ee;
}

.selector-arrow {
  font-size: 10px;
  color: #9ba6b7;
  transition: transform 0.2s;
}

.selector-arrow.rotated {
  transform: rotate(180deg);
}

.class-dropdown {
  position: absolute;
  top: calc(100% + 8px);
  left: 0;
  min-width: 190px;
  background: #141b24;
  border: 1px solid rgba(255, 255, 255, 0.12);
  border-radius: 12px;
  box-shadow: 0 16px 38px rgba(0, 0, 0, 0.45);
  z-index: 100;
  overflow: hidden;
}

.class-item {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 11px 16px;
  cursor: pointer;
  transition: background 0.2s;
}

.class-item:hover {
  background: rgba(255, 255, 255, 0.06);
}

.class-item.selected {
  background: rgba(255, 77, 45, 0.16);
}

.item-name {
  font-size: 13.5px;
  color: #f5f3ee;
  font-weight: 600;
}

.item-count {
  font-size: 12px;
  color: #8f9bad;
}

.empty-dropdown {
  padding: 16px;
  text-align: center;
  color: #8f9bad;
  font-size: 13px;
}

.dropdown-overlay {
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  z-index: 50;
}

.header-center {
  flex: 1;
  max-width: 400px;
  min-width: 200px;
}

.global-search {
  --el-input-border-radius: 10px;
}

.global-search :deep(.el-input__wrapper) {
  background: rgba(255, 255, 255, 0.06);
  border: 1px solid rgba(255, 255, 255, 0.1);
  box-shadow: none;
  transition: all 0.2s;
}

.global-search :deep(.el-input__inner) {
  color: #f5f3ee;
}

.global-search :deep(.el-input__inner::placeholder) {
  color: #7d899b;
}

.global-search :deep(.el-input__wrapper:hover) {
  border-color: rgba(255, 77, 45, 0.65);
}

.global-search :deep(.el-input__wrapper.is-focus) {
  background: rgba(255, 255, 255, 0.1);
  border-color: #ff4d2d;
  box-shadow: 0 0 0 2px rgba(255, 77, 45, 0.18);
}

.global-search :deep(.el-input__prefix) {
  color: #8f9bad;
}

.header-right {
  display: flex;
  align-items: center;
  gap: 16px;
  flex-shrink: 0;
}

@media (max-width: 900px) {
  .header-center {
    display: none;
  }
}

@media (max-width: 600px) {
  .header-left {
    min-width: auto;
  }

  .class-selector-wrapper {
    display: none;
  }
}
</style>
