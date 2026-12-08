<script setup lang="ts">
import { useI18n } from 'vue-i18n';

const { t } = useI18n();
</script>

<template>
    <footer class="footer">
        <div class="footer-content">
            <div class="footer-brand">
                <div class="logo">
                    <img src="/favicon.png" alt="凌空 · 毽影" />
                    <span class="site-title">{{ $t('site.title') }}</span>
                </div>
                <div class="brand-tags">
                    <span>AI 动作评估</span>
                    <span>智慧课堂</span>
                    <span>3D 示范</span>
                </div>
            </div>

            <div class="footer-links">
                <div class="link-group">
                    <div class="link-title">核心功能</div>
                    <div class="link-items">
                        <RouterLink :to="{ name: 'SmartClassView' }" class="menu-item">智慧课堂</RouterLink>
                        <RouterLink :to="{ name: 'aiLearnFriendView' }" class="menu-item">AI 学习伴侣</RouterLink>
                        <RouterLink :to="{ name: 'motionDemoView' }" class="menu-item">3D 动作示范</RouterLink>
                        <RouterLink :to="{ name: 'motionAssessmentView' }" class="menu-item">AI 动作评估</RouterLink>
                        <RouterLink :to="{ name: 'personalHomepageView' }" class="menu-item">个人主页</RouterLink>
                    </div>
                </div>

                <div class="link-group">
                    <div class="link-title">权威链接</div>
                    <div class="link-items">
                        <a target="_blank" rel="noopener noreferrer" href="https://tyj.gd.gov.cn" class="menu-item">广东省体育局</a>
                        <a target="_blank" rel="noopener noreferrer" href="http://jianqiu.sport.org.cn" class="menu-item">中国毽球协会</a>
                        <a target="_blank" rel="noopener noreferrer" href="https://www.sport.gov.cn" class="menu-item">国家体育总局</a>
                    </div>
                </div>

                <div class="link-group">
                    <div class="link-title">平台说明</div>
                    <div class="link-items">
                        <RouterLink :to="{ name: 'homeView' }" class="menu-item">首页概览</RouterLink>
                        <RouterLink :to="{ name: 'login' }" class="menu-item">账号切换</RouterLink>
                    </div>
                </div>
            </div>
        </div>

        <div class="footer-bottom">
            <div class="divider"></div>
            <div class="bottom-content">
                <span class="copyright">{{ t('footer.copyright') }}</span>
                <span class="meta-tag">LINGKONG SHUTTLECOCK ASSESSMENT LAB</span>
            </div>
        </div>
    </footer>
</template>

<style scoped lang="scss">
.footer {
    background: #090c10;
    color: #c8d0dc;
    padding: 64px 56px 32px;
    border-top: 1px solid rgba(255, 255, 255, 0.08);
    font-size: 14px;

    .footer-content {
        display: flex;
        justify-content: space-between;
        max-width: 1380px;
        margin: 0 auto;
        gap: 64px;
        flex-wrap: wrap;
    }

    .footer-brand {
        display: flex;
        flex-direction: column;
        gap: 16px;
        max-width: 340px;

        .logo {
            display: flex;
            align-items: center;
            gap: 12px;

            img {
                height: 44px;
                width: 44px;
                border-radius: 10px;
                background: #ffffff;
                padding: 3px;
            }

            .site-title {
                font-size: 19px;
                font-weight: 800;
                color: #f5f3ee;
                letter-spacing: 0.04em;
            }
        }

        .brand-tags {
            display: flex;
            flex-wrap: wrap;
            gap: 8px;

            span {
                padding: 5px 11px;
                border-radius: 8px;
                border: 1px solid rgba(255, 255, 255, 0.1);
                background: rgba(255, 255, 255, 0.04);
                font-size: 12px;
                font-weight: 600;
                color: #b7c0ce;
            }
        }
    }

    .footer-links {
        display: flex;
        gap: 64px;
        flex-wrap: wrap;

        .link-group {
            min-width: 120px;

            .link-title {
                font-size: 13px;
                font-weight: 700;
                letter-spacing: 0.08em;
                color: #ffffff;
                margin-bottom: 16px;
            }

            .link-items {
                display: flex;
                flex-direction: column;
                gap: 11px;

                a {
                    color: #8b96a7;
                    text-decoration: none;
                    transition: color 0.2s ease;
                    font-size: 13.5px;

                    &:hover {
                        color: #ff6042;
                    }
                }
            }
        }
    }

    .footer-bottom {
        max-width: 1380px;
        margin: 44px auto 0;

        .divider {
            height: 1px;
            background: rgba(255, 255, 255, 0.08);
            margin-bottom: 22px;
        }

        .bottom-content {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 12px;

            .copyright {
                font-size: 12.5px;
                color: #6b7687;
            }

            .meta-tag {
                font-family: ui-monospace, monospace;
                font-size: 11px;
                letter-spacing: 0.12em;
                color: #515b6a;
                margin-right: 60px;
            }
        }
    }
}

@media (max-width: 640px) {
    .footer {
        padding: 48px 18px 28px;
    }
}
</style>
