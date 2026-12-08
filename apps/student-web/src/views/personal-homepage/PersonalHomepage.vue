<script setup lang="ts">
import { onMounted, reactive, ref, useTemplateRef } from 'vue';
import { type User, useUserStore } from '@/stores/userStore';
import Header from '@/views/header/Header.vue';
import UploadAvatar from '@/components/data-entry/UploadAvatar.vue';
import Button from '@/components/common/Button/Button.vue';
import FormItem from '@/components/data-entry/FormItem.vue';
import InputText from '@/components/data-entry/input/input/InputText.vue';
import MySchedule from '@/views/personal-homepage/MySchedule.vue';

const userStore = useUserStore();
onMounted(() => {
    userStore.getMyInfo().then(() => {
        myInfo.username = userStore.myInfo.username;
        myInfo.name = userStore.myInfo.name;
        myInfo.telephone = userStore.myInfo.telephone;
        myInfo.email = userStore.myInfo.email;
    });
});

const cancelModify = () => {
    myInfo.username = userStore.myInfo.username;
    myInfo.name = userStore.myInfo.name;
    myInfo.telephone = userStore.myInfo.telephone;
    myInfo.email = userStore.myInfo.email;
    canInput.value = false;
};

const modify = () => {
    userStore.editMyInfo(myInfo).then(() => {
        canInput.value = false;
    });
};

const motionCourseRef = useTemplateRef<HTMLElement>('base-motion-course');
const myInfo = reactive<User>(userStore.myInfo);

const canInput = ref(false);

const selectedOptionIndex = ref(0);
const options = [
    {
        label: '我的计划',
        pageClassName: 'page-2',
        icon: 'icon-book-open',
        description: '训练计划安排'
    },
    {
        label: '个人资料',
        pageClassName: 'page-1',
        icon: 'icon-bianji',
        description: '基本信息设置'
    },
];

const scrollTo = (index: number) => {
    selectedOptionIndex.value = index;
    const page = motionCourseRef.value?.querySelector(
        `.${options[index].pageClassName}`,
    ) as HTMLElement;
    page.scrollIntoView({
        behavior: 'smooth',
        block: 'center',
    });
};
</script>

<template>
    <div class="personal-homepage" ref="base-motion-course">
        <Header />
        <div class="main">
            <div class="sidebar">
                <div class="sidebar-decoration">
                    <div class="decoration-circle circle-1"></div>
                    <div class="decoration-circle circle-2"></div>
                </div>
                
                <div class="sidebar-header">
                    <div class="user-avatar">
                        <UploadAvatar
                            :src="userStore.myInfo.avatar"
                            @change="(file: File) => userStore.updateAvatar(file)"
                        />
                    </div>
                    <div class="user-info">
                        <div class="user-name">{{ userStore.myInfo.name || '未设置昵称' }}</div>
                        <span v-if="userStore.myInfo.code" class="user-code-pill">ID · {{ userStore.myInfo.code }}</span>
                    </div>
                </div>

                <div class="sidebar-menu">
                    <div
                        v-for="(option, index) in options"
                        :key="index"
                        class="menu-item"
                        :class="{ active: selectedOptionIndex === index }"
                        :style="{ '--delay': `${index * 0.1}s` }"
                        @click="scrollTo(index)"
                    >
                        <div class="menu-item-bg"></div>
                        <div class="menu-item-content">
                            <div class="menu-icon">
                                <span class="iconfont" :class="option.icon"></span>
                                <div class="icon-glow"></div>
                            </div>
                            <div class="menu-info">
                                <span class="menu-text">{{ option.label }}</span>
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

            <div class="right-container">
                <MySchedule class="page-2" />

                <div class="page-1">
                    <a-card title="个人资料" class="profile-card">
                        <FormItem label="用户名" direction="row">
                            <InputText
                                disabled
                                v-model="userStore.myInfo.code"
                            />
                        </FormItem>
                        <FormItem label="昵&nbsp&nbsp&nbsp称" direction="row">
                            <InputText
                                :disabled="!canInput"
                                v-model="myInfo.name"
                            />
                        </FormItem>
                        <FormItem label="手机号" direction="row">
                            <InputText
                                :disabled="!canInput"
                                v-model="myInfo.telephone"
                            />
                        </FormItem>
                        <FormItem label="邮&nbsp&nbsp&nbsp箱" direction="row">
                            <InputText
                                :disabled="!canInput"
                                v-model="myInfo.email"
                            />
                        </FormItem>
                        <div class="btn-box">
                            <Button @click="canInput = true" v-if="!canInput"
                                >编辑</Button
                            >
                            <template v-else>
                                <Button @click="modify">保存</Button>
                                <Button @click="cancelModify">取消</Button>
                            </template>
                        </div>
                    </a-card>
                </div>
            </div>
        </div>
    </div>
</template>

<style scoped lang="scss">
.personal-homepage {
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
            width: 280px;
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
                flex-direction: column;
                align-items: center;
                padding: 32px 24px;
                position: relative;
                z-index: 1;
                border-bottom: 1px solid rgba(255, 255, 255, 0.06);

                .user-avatar {
                    width: 80px;
                    height: 80px;
                    border-radius: 50%;
                    overflow: hidden;
                    border: 2.5px solid #ff4d2d;
                    box-shadow: 0 8px 24px rgba(255, 77, 45, 0.28);
                    margin-bottom: 14px;

                    :deep(.upload-avatar) {
                        width: 100%;
                        height: 100%;

                        img,
                        video {
                            width: 100%;
                            height: 100%;
                            object-fit: cover;
                        }
                    }
                }

                .user-info {
                    display: flex;
                    flex-direction: column;
                    align-items: center;
                    gap: 8px;

                    .user-name {
                        font-size: 16.5px;
                        font-weight: 700;
                        color: #f5f3ee;
                    }

                    .user-code-pill {
                        display: inline-block;
                        padding: 3px 10px;
                        border-radius: 999px;
                        background: rgba(255, 77, 45, 0.14);
                        border: 1px solid rgba(255, 77, 45, 0.3);
                        font-size: 11.5px;
                        font-family: ui-monospace, monospace;
                        color: #ff8c73;
                        letter-spacing: 0.04em;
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

        .right-container {
            flex: 1;
            overflow-y: auto;
            padding: 20px;
            background: #f3efe6;

            .page-1 {
                margin-top: 20px;

                .profile-card {
                    max-width: 460px;
                    border-radius: 16px;
                    box-shadow: 0 12px 30px rgba(20, 24, 31, 0.08);
                    border: 1px solid rgba(20, 24, 31, 0.1);
                    overflow: hidden;

                    :deep(.ant-card-head) {
                        background: #10151d;
                        border-bottom: 1px solid rgba(255, 255, 255, 0.08);

                        .ant-card-head-title {
                            color: #ffffff;
                            font-weight: 700;
                        }
                    }

                    :deep(.ant-card-body) {
                        padding: 24px;
                        background: #ffffff;
                    }

                    .form-item {
                        margin-bottom: 20px;
                    }

                    .btn-box {
                        display: flex;
                        justify-content: flex-end;
                        gap: 12px;
                        margin-top: 24px;
                    }
                }
            }

            .page-2 {
                border-radius: 16px;
                background: #ffffff;
                box-shadow: 0 10px 28px rgba(20, 24, 31, 0.06);
                border: 1px solid rgba(20, 24, 31, 0.1);
                min-height: calc(100% - 16px);
            }
        }
    }
}
</style>