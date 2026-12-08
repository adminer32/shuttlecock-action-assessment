<script setup lang="ts">
import { ref } from 'vue';
import Header from '@/views/header/Header.vue';
import AiClassView from './AiClassView.vue';
import ClassReplayView from './ClassReplayView.vue';
import SmartClassView from './CourseCenterView.vue';

const activeTab = ref('smartClass');

const tabs = [
    {
        id: 'smartClass',
        name: '课程中心',
        icon: 'icon-book-open',
        description: '系统课程学习'
    },
    {
        id: 'classReplay',
        name: '课堂回放',
        icon: 'icon-bofang',
        description: '视频回看复习'
    },
    {
        id: 'aiClass',
        name: 'AI课堂',
        icon: 'icon-Ai',
        description: '智能学习分析'
    }
];

const setActiveTab = (tabId: string) => {
    activeTab.value = tabId;
};
</script>

<template>
    <div class="smart-class">
        <Header />
        <div class="main">
            <div class="sidebar">
                <div class="sidebar-decoration">
                    <div class="decoration-circle circle-1"></div>
                    <div class="decoration-circle circle-2"></div>
                </div>
                
                <div class="sidebar-header">
                    <div class="header-icon">
                        <svg viewBox="0 0 24 24" width="22" height="22" fill="none" stroke="#ffffff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z" />
                            <path d="M22 3h-6a4 4 0 0 0-4 4v14a3 3 0 0 1 3-3h7z" />
                        </svg>
                    </div>
                    <div class="header-text">
                        <h3>智慧课堂</h3>
                    </div>
                </div>

                <div class="sidebar-menu">
                    <div 
                        v-for="(tab, index) in tabs" 
                        :key="tab.id"
                        class="menu-item"
                        :class="{ active: activeTab === tab.id }"
                        :style="{ '--delay': `${index * 0.1}s` }"
                        @click="setActiveTab(tab.id)"
                    >
                        <div class="menu-item-bg"></div>
                        <div class="menu-item-content">
                            <div class="menu-icon">
                                <span class="iconfont" :class="tab.icon"></span>
                                <div class="icon-glow"></div>
                            </div>
                            <div class="menu-info">
                                <span class="menu-text">{{ tab.name }}</span>
                            </div>
                            <div class="active-indicator"></div>
                        </div>
                    </div>
                </div>

                <div class="sidebar-footer">
                    <div class="footer-decoration"></div>
                    <div class="footer-text">
                        <span>凌空 · 毽影 · LINGKONG LAB</span>
                    </div>
                </div>
            </div>
            
            <div class="content">
                <SmartClassView v-if="activeTab === 'smartClass'" />
                <ClassReplayView v-else-if="activeTab === 'classReplay'" />
                <AiClassView v-else-if="activeTab === 'aiClass'" />
            </div>
        </div>
    </div>
</template>

<style scoped lang="scss">
.smart-class {
    display: flex;
    flex-direction: column;
    height: 100vh;
    overflow: hidden;
    background: #f3efe6;

    .main {
        flex: 1;
        display: flex;
        flex-direction: row;
        overflow: hidden;

        .sidebar {
            width: 260px;
            background: #10151d;
            border-right: 1px solid rgba(255, 255, 255, 0.08);
            display: flex;
            flex-direction: column;
            position: relative;
            overflow: hidden;
            box-shadow: 4px 0 24px rgba(0, 0, 0, 0.16);

            .sidebar-decoration {
                position: absolute;
                top: 0;
                left: 0;
                right: 0;
                height: 200px;
                pointer-events: none;
                overflow: hidden;

                .decoration-circle {
                    position: absolute;
                    border-radius: 50%;
                    background: radial-gradient(circle, rgba(255, 77, 45, 0.2) 0%, transparent 70%);

                    &.circle-1 {
                        width: 180px;
                        height: 180px;
                        top: -60px;
                        right: -60px;
                    }

                    &.circle-2 {
                        width: 120px;
                        height: 120px;
                        top: 80px;
                        left: -40px;
                        background: radial-gradient(circle, rgba(0, 229, 160, 0.12) 0%, transparent 70%);
                    }
                }
            }

            .sidebar-header {
                display: flex;
                align-items: center;
                gap: 14px;
                padding: 26px 22px;
                position: relative;
                z-index: 1;
                border-bottom: 1px solid rgba(255, 255, 255, 0.06);

                .header-icon {
                    width: 46px;
                    height: 46px;
                    border-radius: 12px;
                    background: #ff4d2d;
                    display: flex;
                    align-items: center;
                    justify-content: center;
                    box-shadow: 0 8px 20px rgba(255, 77, 45, 0.32);

                    .iconfont {
                        font-size: 22px;
                        color: #fff;
                    }
                }

                .header-text {
                    h3 {
                        margin: 0;
                        font-size: 17px;
                        font-weight: 700;
                        color: #ffffff;
                        letter-spacing: 0.5px;
                    }

                    p {
                        margin: 2px 0 0 0;
                        font-size: 11px;
                        color: #8f9bad;
                        letter-spacing: 0.8px;
                        text-transform: uppercase;
                    }
                }
            }

            .sidebar-menu {
                flex: 1;
                padding: 16px 14px;
                display: flex;
                flex-direction: column;
                gap: 8px;
                position: relative;
                z-index: 1;

                .menu-item {
                    position: relative;
                    border-radius: 12px;
                    overflow: hidden;
                    cursor: pointer;
                    transition: all 0.22s ease;

                    .menu-item-bg {
                        position: absolute;
                        inset: 0;
                        background: rgba(255, 255, 255, 0.04);
                        opacity: 0;
                        transition: opacity 0.2s ease;
                    }

                    &:hover {
                        .menu-item-bg {
                            opacity: 1;
                        }
                    }

                    &.active {
                        .menu-item-bg {
                            opacity: 1;
                            background: rgba(255, 77, 45, 0.14);
                        }

                        .menu-icon {
                            background: #ff4d2d;

                            .iconfont {
                                color: #fff;
                            }
                        }

                        .menu-info {
                            .menu-text {
                                color: #ffffff;
                                font-weight: 700;
                            }

                            .menu-desc {
                                color: #ff9c88;
                            }
                        }

                        .active-indicator {
                            width: 3.5px;
                            height: 66%;
                            background: #ff4d2d;
                            border-radius: 0 4px 4px 0;
                        }
                    }

                    .menu-item-content {
                        display: flex;
                        align-items: center;
                        gap: 13px;
                        padding: 14px 16px;
                        position: relative;

                        .menu-icon {
                            width: 40px;
                            height: 40px;
                            border-radius: 10px;
                            background: rgba(255, 255, 255, 0.06);
                            display: flex;
                            align-items: center;
                            justify-content: center;
                            position: relative;
                            transition: all 0.22s ease;

                            .iconfont {
                                font-size: 19px;
                                color: #9ba6b7;
                                transition: all 0.22s ease;
                                position: relative;
                                z-index: 1;
                            }

                            .icon-glow {
                                display: none;
                            }
                        }

                        .menu-info {
                            display: flex;
                            flex-direction: column;
                            gap: 2px;

                            .menu-text {
                                font-size: 14.5px;
                                font-weight: 600;
                                color: #d6dde8;
                            }

                            .menu-desc {
                                font-size: 11.5px;
                                color: #7c8798;
                            }
                        }

                        .active-indicator {
                            position: absolute;
                            left: 0;
                            top: 50%;
                            transform: translateY(-50%);
                            width: 0;
                            height: 0;
                            transition: all 0.22s ease;
                        }
                    }
                }
            }

            .sidebar-footer {
                padding: 18px 20px;
                position: relative;
                z-index: 1;

                .footer-decoration {
                    height: 1px;
                    background: rgba(255, 255, 255, 0.08);
                    margin-bottom: 14px;
                }

                .footer-text {
                    display: flex;
                    align-items: center;
                    justify-content: center;

                    span {
                        font-size: 11px;
                        font-family: ui-monospace, monospace;
                        color: #6d788a;
                        letter-spacing: 0.08em;
                    }
                }
            }
        }

        .content {
            flex: 1;
            height: 100%;
            overflow: hidden;
            background: #f3efe6;
        }
    }
}
</style>