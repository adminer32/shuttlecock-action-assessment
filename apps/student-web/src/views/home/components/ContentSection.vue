<script lang="ts" setup>
import { computed, ref } from 'vue';
import ShuttlecockSport from './ContentSection/ShuttlecockSport.vue';
import ShuttlecockIntroduction from './ContentSection/ShuttlecockIntroduction.vue';
import ShuttlecockHistory from './ContentSection/ShuttlecockHistory.vue';
import ShuttlecockClassification from './ContentSection/ShuttlecockClassification.vue';
import ShuttlecockDevelopment from './ContentSection/ShuttlecockDevelopment.vue';

import img1 from '@/assets/content-section/踢毽子.png';
import img2 from '@/assets/content-section/毽球的介绍.png';
import img3 from '@/assets/content-section/毽球的起源.png';
import img4 from '@/assets/content-section/毽球的分类.png';
import img5 from '@/assets/content-section/毽球的发展.png';

const chapters = [
    {
        id: 1,
        num: '01',
        short: '运动概览',
        title: '踢毽子（体育运动）',
        tag: 'TRADITIONAL SPORT',
        component: ShuttlecockSport,
        image: img1,
        summary: '隔网相争的民族传统体育项目，融合脚法、身法与节奏控制。',
    },
    {
        id: 2,
        num: '02',
        short: '项目介绍',
        title: '毽球介绍',
        tag: 'SPORT OVERVIEW',
        component: ShuttlecockIntroduction,
        image: img2,
        summary: '从民间踢毽演变而来的现代竞技项目，兼顾趣味与高对抗性。',
    },
    {
        id: 3,
        num: '03',
        short: '历史渊源',
        title: '毽球的历史起源',
        tag: 'HERITAGE & HISTORY',
        component: ShuttlecockHistory,
        image: img3,
        summary: '起源于汉代，盛行于唐宋，明清形成竞赛雏形与精湛技艺。',
    },
    {
        id: 4,
        num: '04',
        short: '项目分类',
        title: '毽球的分类',
        tag: 'DISCIPLINES',
        component: ShuttlecockClassification,
        image: img4,
        summary: '分为技巧观赏型「花毽」与隔网对抗型「网毽」两大体系。',
    },
    {
        id: 5,
        num: '05',
        short: '现代发展',
        title: '毽球的发展',
        tag: 'MODERN EVOLUTION',
        component: ShuttlecockDevelopment,
        image: img5,
        summary: '进入正式竞赛体系并在全国高校与大众体育中持续普及。',
    },
];

const activeIdx = ref(0);
const currentChapter = computed(() => chapters[activeIdx.value]);

const nextChapter = () => {
    activeIdx.value = (activeIdx.value + 1) % chapters.length;
};
</script>

<template>
    <section class="culture-showcase">
        <div class="showcase-bg-grid" aria-hidden="true"></div>
        <div class="showcase-bg-glow" aria-hidden="true"></div>
        <div class="showcase-container">
            <header class="section-head">
                <div class="head-left">
                    <span class="section-kicker">SHUTTLECOCK ARCHIVE · 文化志</span>
                    <h2>两千年羽球脉络，从民间游艺到现代竞技</h2>
                </div>
                <span class="head-count">共 {{ chapters.length }} 章 · 点击切换</span>
            </header>

            <nav class="chapter-rail" role="tablist">
                <button
                    v-for="(item, idx) in chapters"
                    :key="item.id"
                    role="tab"
                    :aria-selected="idx === activeIdx"
                    class="chapter-tab"
                    :class="{ active: idx === activeIdx }"
                    @click="activeIdx = idx"
                >
                    <span class="tab-num">{{ item.num }}</span>
                    <span class="tab-name">{{ item.short }}</span>
                </button>
            </nav>

            <div class="magazine-spread">
                <div class="visual-frame">
                    <img
                        :src="currentChapter.image"
                        :alt="currentChapter.title"
                        class="frame-img"
                    />
                    <div class="frame-vignette"></div>
                    <div class="frame-caption">
                        <span class="caption-tag">{{ currentChapter.tag }}</span>
                        <p>{{ currentChapter.summary }}</p>
                    </div>
                </div>

                <article class="editorial-body">
                    <div class="article-meta">
                        <span class="chapter-badge">CHAPTER {{ currentChapter.num }}</span>
                        <span class="chapter-total">{{ activeIdx + 1 }} / {{ chapters.length }}</span>
                    </div>

                    <h3 class="article-title">{{ currentChapter.title }}</h3>

                    <div class="article-content">
                        <component :is="currentChapter.component" />
                    </div>

                    <div class="article-footer">
                        <div class="dot-indicators">
                            <button
                                v-for="(item, idx) in chapters"
                                :key="item.id"
                                class="dot-btn"
                                :class="{ active: idx === activeIdx }"
                                :aria-label="item.title"
                                @click="activeIdx = idx"
                            />
                        </div>
                        <button class="next-btn" @click="nextChapter">
                            下一章：{{ chapters[(activeIdx + 1) % chapters.length].short }} →
                        </button>
                    </div>
                </article>
            </div>
        </div>
    </section>
</template>

<style scoped lang="scss">
.culture-showcase {
    position: relative;
    overflow: hidden;
    width: 100%;
    background: #0e131a;
    color: #f4f1ea;
    padding: 88px 56px;

    .showcase-bg-grid {
        position: absolute;
        inset: 0;
        background-image:
            linear-gradient(rgba(255, 255, 255, 0.025) 1px, transparent 1px),
            linear-gradient(90deg, rgba(255, 255, 255, 0.025) 1px, transparent 1px);
        background-size: 64px 64px;
        mask-image: radial-gradient(ellipse 80% 70% at 50% 45%, #000 35%, transparent 100%);
        pointer-events: none;
    }

    .showcase-bg-glow {
        position: absolute;
        left: -140px;
        top: 12%;
        width: 540px;
        height: 540px;
        border-radius: 50%;
        background: radial-gradient(
            circle,
            rgba(255, 77, 45, 0.13) 0%,
            rgba(0, 229, 160, 0.045) 48%,
            transparent 72%
        );
        pointer-events: none;
        animation: showcaseGlowDrift 19s ease-in-out infinite alternate;
        will-change: transform, opacity;
    }

    .showcase-container {
        position: relative;
        z-index: 1;
        max-width: 1380px;
        margin: 0 auto;
        display: flex;
        flex-direction: column;
        gap: 32px;
    }

    .section-head {
        display: flex;
        justify-content: space-between;
        align-items: flex-end;
        gap: 32px;
        flex-wrap: wrap;

        .section-kicker {
            display: inline-block;
            font-size: 12px;
            font-weight: 700;
            letter-spacing: 0.16em;
            color: #ff6042;
            margin-bottom: 10px;
        }

        h2 {
            margin: 0;
            font-size: clamp(26px, 3vw, 40px);
            font-weight: 800;
            color: #ffffff;
            line-height: 1.2;
        }

        .head-count {
            padding: 7px 14px;
            border-radius: 999px;
            border: 1px solid rgba(255, 255, 255, 0.12);
            background: rgba(255, 255, 255, 0.04);
            font-size: 12.5px;
            font-weight: 600;
            color: #c8d0dc;
            white-space: nowrap;
        }
    }

    .chapter-rail {
        display: grid;
        grid-template-columns: repeat(5, minmax(0, 1fr));
        gap: 10px;

        .chapter-tab {
            display: flex;
            align-items: center;
            gap: 10px;
            padding: 14px 16px;
            border-radius: 12px;
            border: 1px solid rgba(255, 255, 255, 0.1);
            background: rgba(255, 255, 255, 0.025);
            color: #9ba6b7;
            cursor: pointer;
            transition: all 0.2s ease;
            text-align: left;

            .tab-num {
                font-family: 'DIN Alternate', ui-monospace, monospace;
                font-size: 15px;
                font-weight: 700;
                color: #6f7a8b;
            }

            .tab-name {
                font-size: 14px;
                font-weight: 600;
            }

            &:hover {
                border-color: rgba(255, 255, 255, 0.28);
                color: #ffffff;
            }

            &.active {
                background: #ff4d2d;
                border-color: #ff4d2d;
                color: #ffffff;

                .tab-num {
                    color: rgba(255, 255, 255, 0.85);
                }
            }
        }
    }

    .magazine-spread {
        display: grid;
        grid-template-columns: minmax(0, 1fr) minmax(0, 1.15fr);
        gap: 28px;
        min-height: 460px;
    }

    .visual-frame {
        position: relative;
        border-radius: 20px;
        overflow: hidden;
        border: 1px solid rgba(255, 255, 255, 0.1);
        min-height: 400px;
        background: #161d27;

        .frame-img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            display: block;
            transition: transform 0.5s ease;
        }

        &:hover .frame-img {
            transform: scale(1.04);
        }

        .frame-vignette {
            position: absolute;
            inset: 0;
            background: linear-gradient(
                180deg,
                rgba(11, 15, 20, 0.08) 0%,
                rgba(11, 15, 20, 0.35) 55%,
                rgba(11, 15, 20, 0.92) 100%
            );
        }

        .frame-caption {
            position: absolute;
            left: 26px;
            right: 26px;
            bottom: 24px;
            z-index: 2;

            .caption-tag {
                display: inline-block;
                padding: 4px 10px;
                border-radius: 6px;
                background: rgba(255, 77, 45, 0.9);
                color: #ffffff;
                font-size: 11px;
                font-weight: 700;
                letter-spacing: 0.1em;
                margin-bottom: 10px;
            }

            p {
                margin: 0;
                font-size: 15px;
                line-height: 1.65;
                color: #f4f1ea;
            }
        }
    }

    .editorial-body {
        border-radius: 20px;
        border: 1px solid rgba(255, 255, 255, 0.1);
        background: #141b24;
        padding: 36px 38px;
        display: flex;
        flex-direction: column;
    }

    .article-meta {
        display: flex;
        justify-content: space-between;
        align-items: center;
        margin-bottom: 14px;

        .chapter-badge {
            font-family: ui-monospace, monospace;
            font-size: 12px;
            font-weight: 700;
            letter-spacing: 0.14em;
            color: #00e5a0;
        }

        .chapter-total {
            font-family: 'DIN Alternate', ui-monospace, monospace;
            font-size: 13px;
            color: #7c8798;
        }
    }

    .article-title {
        margin: 0 0 20px;
        font-size: 28px;
        font-weight: 800;
        color: #ffffff;
        line-height: 1.3;
    }

    .article-content {
        flex: 1;
        overflow-y: auto;
        max-height: 310px;
        padding-right: 8px;

        &::-webkit-scrollbar {
            width: 5px;
        }

        &::-webkit-scrollbar-thumb {
            background: rgba(255, 255, 255, 0.2);
            border-radius: 999px;
        }

        :deep(.shuttlecock-sport),
        :deep(.shuttlecock-introduction),
        :deep(.shuttlecock-history),
        :deep(.shuttlecock-classification),
        :deep(.shuttlecock-development) {
            padding: 0;

            h2 {
                display: none;
            }

            p,
            li {
                color: #d3dae4;
                font-size: 15px;
                line-height: 1.85;
            }

            ul {
                padding-left: 20px;
                margin: 10px 0 14px;
            }

            .source {
                margin-top: 16px;
                color: #7d899b;
                font-size: 13px;
            }

            .source-link {
                color: #ff795e;
            }
        }
    }

    .article-footer {
        margin-top: 24px;
        padding-top: 18px;
        border-top: 1px solid rgba(255, 255, 255, 0.08);
        display: flex;
        justify-content: space-between;
        align-items: center;

        .dot-indicators {
            display: flex;
            gap: 8px;

            .dot-btn {
                width: 8px;
                height: 8px;
                padding: 0;
                border: none;
                border-radius: 999px;
                background: rgba(255, 255, 255, 0.2);
                cursor: pointer;
                transition: all 0.25s ease;

                &.active {
                    width: 26px;
                    background: #ff4d2d;
                }
            }
        }

        .next-btn {
            padding: 9px 16px;
            border-radius: 8px;
            border: 1px solid rgba(255, 255, 255, 0.16);
            background: transparent;
            color: #f4f1ea;
            font-size: 13px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.2s ease;

            &:hover {
                border-color: #ff4d2d;
                color: #ff795e;
            }
        }
    }
}

@keyframes showcaseGlowDrift {
    0% {
        transform: translate3d(0, 0, 0) scale(0.95);
        opacity: 0.78;
    }
    100% {
        transform: translate3d(70px, -36px, 0) scale(1.08);
        opacity: 1;
    }
}

@media (prefers-reduced-motion: reduce) {
    .culture-showcase .showcase-bg-glow {
        animation: none !important;
    }
}

@media (max-width: 1024px) {
    .culture-showcase {
        padding: 64px 28px;

        .chapter-rail {
            grid-template-columns: repeat(2, minmax(0, 1fr));
        }

        .magazine-spread {
            grid-template-columns: 1fr;
        }
    }
}

@media (max-width: 640px) {
    .culture-showcase {
        padding: 48px 18px;

        .editorial-body {
            padding: 24px 20px;
        }
    }
}
</style>
