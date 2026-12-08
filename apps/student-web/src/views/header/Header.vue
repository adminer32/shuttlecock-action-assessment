<script lang="ts" setup>
import Dropdown from '@/components/navigation/Dropdown.vue';
import { useUserStore } from '@/stores/userStore';
import CenterOption from './CenterOption.vue';
import Avatar from '@/components/data-display/Avatar.vue';
import { useI18n } from 'vue-i18n';
import { useRouter } from 'vue-router';
import PersonIcon from '@/assets/nav/Person.svg';
import LogOutIcon from '@/assets/nav/LogOut.svg';
import defaultAvatar from '@/assets/home-view/avatar.svg';
import { computed } from 'vue';

const router = useRouter();
const userStore = useUserStore();
const { t } = useI18n();

const isLoggedIn = computed(() => userStore.myInfo.name !== '请登陆');

const handleLogout = () => {
  localStorage.removeItem('access_token');
  localStorage.removeItem('refresh_token');
  userStore.myInfo.name = '请登陆';
  userStore.myInfo.username = '请登陆';
  userStore.myInfo.avatar = defaultAvatar;
  router.push({ name: 'login' });
};
</script>
<template>
    <header class="header" ref="header">
        <div class="left">
            <img class="logo" src="/favicon.png" alt="" />
            <div class="site-title">{{ t('site.title') }}</div>
        </div>
        <CenterOption />
        <div class="right">
            <Dropdown :show-box-shadow="true">
                <template #trigger>
                    <div class="trigger" @click="!isLoggedIn && router.push({ name: 'login' })">
                        <Avatar :src="userStore.myInfo.avatar" />
                        <div class="my-info">
                            <div class="username">
                                {{ userStore.myInfo.name }}
                            </div>
                        </div>
                        <i class="iconfont icon-xia"></i>
                    </div>
                </template>
                <div v-if="isLoggedIn" class="dropdown-card">
                    <div class="user-info-section">
                        <Avatar :src="userStore.myInfo.avatar" class="user-avatar" />
                        <div class="user-details">
                            <div class="user-name">{{ userStore.myInfo.name }}</div>
                        </div>
                    </div>
                    <div class="divider"></div>
                    <div
                        class="item"
                        @click="router.push({ name: 'personalHomepageView' })"
                    >
                        <img class="item-icon" :src="PersonIcon" alt="个人信息" />
                        个人信息
                    </div>
                    <div class="divider"></div>
                    <div
                        class="item"
                        @click="handleLogout"
                    >
                        <img class="item-icon" :src="LogOutIcon" alt="退出登录" />
                        退出登录
                    </div>
                </div>
            </Dropdown>
        </div>
    </header>
</template>

<style lang="scss" scoped>
.header {
    height: $header-height;
    padding: 0 44px;
    display: grid;
    align-items: center;
    justify-content: center;
    grid-template-columns: 1fr 1fr 1fr;
    grid-template-rows: 100%;
    gap: 20px;
    position: sticky;
    top: 0;
    z-index: 100;
    white-space: nowrap;
    background-color: rgba(11, 15, 20, 0.92);
    backdrop-filter: blur(16px);
    -webkit-backdrop-filter: blur(16px);
    border-bottom: 1px solid rgba(255, 255, 255, 0.08);
    box-shadow: 0 8px 28px rgba(0, 0, 0, 0.22);

    .left {
        height: 100%;
        display: flex;
        align-items: center;
        justify-content: flex-start;
        font-size: 1.45rem;
        white-space: nowrap;
        font-weight: 800;

        .logo {
            height: 38px;
            width: 38px;
            margin-right: 12px;
            background-color: #fff;
            padding: 2px;
            border-radius: 10px;
            object-fit: contain;
        }

        .site-title {
            color: #f5f3ee;
            letter-spacing: 0.04em;
        }
    }

    .right {
        justify-content: flex-end;
        height: 100%;
        display: flex;
        align-items: center;
        gap: 16px;

        .dropdown {
            display: flex;
            flex-direction: row;
            align-items: center;

            .trigger {
                display: flex;
                flex-direction: row;
                align-items: center;
                gap: 8px;
                padding: 4px 12px 4px 5px;
                border-radius: 999px;
                background: rgba(255, 255, 255, 0.05);
                border: 1px solid rgba(255, 255, 255, 0.1);
                cursor: pointer;
                transition: border-color 0.2s ease, background-color 0.2s ease;

                &:hover {
                    border-color: rgba(255, 77, 45, 0.65);
                    background: rgba(255, 255, 255, 0.08);
                }

                .avatar {
                    $size: 32px;
                    width: $size;
                    height: $size;
                    border-radius: 50%;
                    background-color: #2b3340;
                    border: 1.5px solid #ff4d2d;
                }

                .my-info {
                    .username {
                        font-size: 13.5px;
                        font-weight: 600;
                        color: #f5f3ee;
                    }
                    .login-day-count {
                        font-size: 12px;
                    }
                }

                .icon-xia {
                    font-size: 11px;
                    color: #9ba6b7;
                    margin-left: 2px;
                }
            }

            .dropdown-card {
                background-color: #141b24;
                border: 1px solid rgba(255, 255, 255, 0.12);
                box-shadow: 0 18px 44px rgba(0, 0, 0, 0.45);
                border-radius: 14px;
                width: 232px;
                z-index: 1000;
                padding: 0;
                overflow: hidden;

                .user-info-section {
                    display: flex;
                    align-items: center;
                    padding: 16px;
                    gap: 12px;
                    background: rgba(255, 255, 255, 0.03);

                    .user-avatar {
                        $size: 44px;
                        width: $size;
                        height: $size;
                        border-radius: 50%;
                        background-color: #2b3340;
                        border: 2px solid #ff4d2d;
                    }

                    .user-details {
                        flex: 1;

                        .user-name {
                            font-size: 15px;
                            font-weight: 700;
                            color: #ffffff;
                            margin-bottom: 2px;
                        }

                        .user-role {
                            font-size: 12px;
                            color: #8f9bad;
                        }
                    }
                }

                .divider {
                    height: 1px;
                    background-color: rgba(255, 255, 255, 0.08);
                    margin: 0;
                }

                .item {
                    display: flex;
                    align-items: center;
                    padding: 12px 16px;
                    border-radius: 0;
                    gap: 12px;
                    color: #d6dde8;
                    font-size: 14px;
                    cursor: pointer;
                    transition: background-color 0.2s ease, color 0.2s ease;

                    &:hover {
                        background-color: rgba(255, 77, 45, 0.14);
                        color: #ffffff;
                    }

                    .item-icon {
                        width: 16px;
                        height: 16px;
                        filter: brightness(0) invert(0.9);
                    }
                }
            }
        }
    }

    @media (max-width: 960px) {
        display: flex;
        align-items: center;
        justify-content: space-between;
        padding: 0 14px;
        gap: 8px;

        .left {
            font-size: 1rem;
            flex-shrink: 0;

            .logo {
                height: 32px;
                width: 32px;
                margin-right: 4px;
            }

            .site-title {
                display: none;
            }
        }

        .right {
            flex-shrink: 0;
            gap: 6px;

            .dropdown .trigger {
                padding: 2px;
                background: transparent;
                border-color: transparent;

                .avatar {
                    width: 30px;
                    height: 30px;
                }

                .my-info,
                .icon-xia {
                    display: none;
                }
            }
        }
    }
}
</style>
