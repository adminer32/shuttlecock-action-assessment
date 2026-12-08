<script lang="ts" setup>
import { onMounted, onUnmounted, ref, useTemplateRef } from 'vue';
import { useRouter } from 'vue-router';
import * as echarts from 'echarts';
import Header from '@/views/header/Header.vue';
import WebsiteIntroduction from '@/views/home/components/WebsiteIntroduction.vue';
import ContentSection from '@/views/home/components/ContentSection.vue';
import QuestionsAndAnswers from '@/views/home/components/QuestionsAndAnswers.vue';
import Footer from '@/views/home/components/Footer.vue';

const router = useRouter();
const homeRef = useTemplateRef<HTMLElement>('home-view');
const modulesRef = useTemplateRef<HTMLElement>('modules-section');
const radarRef = useTemplateRef<HTMLElement>('radar-chart');

const showBackToTop = ref(false);

const onScroll = () => {
    const top = homeRef.value?.scrollTop ?? 0;
    showBackToTop.value = top > 420;
};

const scrollToModules = () => {
    modulesRef.value?.scrollIntoView({ behavior: 'smooth', block: 'start' });
};

const backToTop = () => {
    homeRef.value?.scrollTo({ top: 0, behavior: 'smooth' });
};

let radarChart: echarts.ECharts | null = null;
let radarTimer: ReturnType<typeof setInterval> | null = null;
let radarResizeObserver: ResizeObserver | null = null;

const radarSnapshots = [
    [86, 91, 88, 84],
    [92, 85, 90, 89],
    [88, 93, 84, 91],
];
let snapshotIdx = 0;

const renderRadar = () => {
    if (!radarChart) return;
    const vals = radarSnapshots[snapshotIdx % radarSnapshots.length];
    snapshotIdx++;

    radarChart.setOption({
        backgroundColor: 'transparent',
        radar: {
            indicator: [
                { name: '髋关节', max: 100 },
                { name: '膝关节', max: 100 },
                { name: '踝关节', max: 100 },
                { name: '抬脚高度', max: 100 },
            ],
            center: ['50%', '52%'],
            radius: '68%',
            splitNumber: 4,
            axisName: {
                color: '#c8d0dc',
                fontSize: 12,
                fontWeight: 600,
            },
            axisLine: {
                lineStyle: { color: 'rgba(255,255,255,0.14)' },
            },
            splitLine: {
                lineStyle: { color: 'rgba(255,255,255,0.1)' },
            },
            splitArea: {
                areaStyle: {
                    color: ['rgba(255,255,255,0.02)', 'rgba(255,255,255,0.04)'],
                },
            },
        },
        series: [
            {
                type: 'radar',
                data: [
                    {
                        value: [95, 95, 94, 93],
                        name: '标准范式',
                        lineStyle: {
                            width: 1.5,
                            type: 'dashed',
                            color: '#00e5a0',
                        },
                        itemStyle: { color: '#00e5a0' },
                        symbolSize: 4,
                    },
                    {
                        value: vals,
                        name: '实时评估',
                        areaStyle: {
                            color: 'rgba(255, 77, 45, 0.28)',
                        },
                        lineStyle: {
                            width: 2.2,
                            color: '#ff4d2d',
                        },
                        itemStyle: { color: '#ff4d2d' },
                        symbolSize: 6,
                    },
                ],
            },
        ],
    });
};

onMounted(() => {
    if (radarRef.value) {
        radarChart = echarts.init(radarRef.value);
        renderRadar();
        radarTimer = setInterval(renderRadar, 2600);
        radarResizeObserver = new ResizeObserver(() => {
            radarChart?.resize();
        });
        radarResizeObserver.observe(radarRef.value);
    }
});

onUnmounted(() => {
    if (radarTimer) clearInterval(radarTimer);
    radarResizeObserver?.disconnect();
    radarChart?.dispose();
    radarChart = null;
});
</script>

<template>
    <div class="home-view" ref="home-view" @scroll="onScroll">
        <Header />

        <WebsiteIntroduction @scrollToModules="scrollToModules" />

        <!-- 核心功能 Bento 矩阵 -->
        <section class="bento-section" ref="modules-section">
            <div class="bento-bg-aura" aria-hidden="true"></div>
            <div class="bento-bg-dots" aria-hidden="true"></div>
            <div class="bento-container">
                <header class="bento-header">
                    <div>
                        <span class="bento-kicker">PLATFORM WORKSPACE · 四维智训矩阵</span>
                        <h2>从标准动作拆解到量化评分，全链路直达</h2>
                    </div>
                    <p>
                        点击任意功能模块即可进入对应工作台，数据与学习记录自动同步。
                    </p>
                </header>

                <div class="bento-grid">
                    <!-- 01 主卡片：AI 动作评估（含实时 ECharts 雷达） -->
                    <article
                        class="bento-card card-featured"
                        @click="router.push({ name: 'motionAssessmentView' })"
                    >
                        <div class="featured-left">
                            <div class="card-top">
                                <span class="card-index">01</span>
                                <span class="card-pill pill-hot">AI BIOMECHANICS</span>
                            </div>
                            <h3>AI 动作评估与体质分析</h3>
                            <div class="feature-tags">
                                <span>关键点姿态追踪</span>
                                <span>髋 / 膝 / 踝发力拆解</span>
                                <span>多维评分雷达</span>
                                <span>体质成分可视化</span>
                            </div>
                            <span class="card-cta">
                                立即进入评估中心 <i>→</i>
                            </span>
                        </div>
                        <div class="featured-right">
                            <div class="radar-legend">
                                <span><i class="dot-vermilion"></i>实时评估</span>
                                <span><i class="dot-jade"></i>标准范式</span>
                            </div>
                            <div ref="radar-chart" class="radar-canvas"></div>
                        </div>
                    </article>

                    <!-- 02 智慧课堂 -->
                    <article
                        class="bento-card card-light"
                        @click="router.push({ name: 'SmartClassView' })"
                    >
                        <div class="card-top">
                            <span class="card-index">02</span>
                            <span class="card-pill">SMART CLASSROOM</span>
                        </div>
                        <h3>智慧课堂 · 课程与回放</h3>
                        <p>
                            覆盖基础入门到综合对抗的课程树，支持课堂回放、进度续播与 AI 课堂要点分析。
                        </p>
                        <div class="mini-list">
                            <span>课程中心</span>
                            <span>课堂回放</span>
                            <span>AI 课堂讲解</span>
                        </div>
                        <span class="card-cta dark">进入智慧课堂 <i>→</i></span>
                    </article>

                    <!-- 03 AI 学习伴侣 -->
                    <article
                        class="bento-card card-light"
                        @click="router.push({ name: 'aiLearnFriendView' })"
                    >
                        <div class="card-top">
                            <span class="card-index">03</span>
                            <span class="card-pill">AI COMPANION</span>
                        </div>
                        <h3>AI 学习伴侣</h3>
                        <p>
                            流式对话实时答疑，支持上传训练音视频自动转写、提炼关键词并一键润色学习笔记。
                        </p>
                        <div class="ai-preview-chip">
                            <span class="chip-prompt">Q: 盘踢时如何避免球路偏斜？</span>
                            <span class="chip-status">DeepSeek 流式响应</span>
                        </div>
                        <span class="card-cta dark">启动 AI 伴侣 <i>→</i></span>
                    </article>

                    <!-- 04 3D 动作示范 -->
                    <article
                        class="bento-card card-ink"
                        @click="router.push({ name: 'motionDemoView' })"
                    >
                        <div class="card-top">
                            <span class="card-index">04</span>
                            <span class="card-pill pill-jade">3D MOTION DEMO</span>
                        </div>
                        <h3>3D 大师动作示范</h3>
                        <div class="ink-tags">
                            <span>360° 自由视角</span>
                            <span>逐帧慢放</span>
                            <span>骨骼透视</span>
                        </div>
                        <div class="skeleton-strip" aria-hidden="true">
                            <svg viewBox="0 0 220 56">
                                <line x1="12" y1="48" x2="208" y2="48" stroke="rgba(255,255,255,0.14)" />
                                <polyline points="42,18 52,30 46,46" fill="none" stroke="#00e5a0" stroke-width="2" />
                                <polyline points="52,30 68,36 82,24" fill="none" stroke="#ff4d2d" stroke-width="2.2" />
                                <circle cx="42" cy="13" r="4" fill="#f5f3ee" />
                                <circle cx="82" cy="24" r="3.5" fill="#ff4d2d" />
                                <path class="mini-arc-flow" d="M 88 22 Q 135 2 184 26" fill="none" stroke="#ff6b4a" stroke-width="1.6" stroke-dasharray="4 3" />
                                <circle cx="184" cy="26" r="4" fill="#00e5a0" />
                            </svg>
                        </div>
                        <span class="card-cta">进入 3D 示范 <i>→</i></span>
                    </article>

                    <!-- 05 个人运动主页 -->
                    <article
                        class="bento-card card-accent-paper"
                        @click="router.push({ name: 'personalHomepageView' })"
                    >
                        <div class="card-top">
                            <span class="card-index">05</span>
                            <span class="card-pill">PROFILE &amp; SCHEDULE</span>
                        </div>
                        <h3>个人运动主页</h3>
                        <p>
                            统一管理训练打卡、周成长趋势曲线、日程安排与个人档案，清晰追踪每一次进步。
                        </p>
                        <span class="card-cta dark">查看个人主页 <i>→</i></span>
                    </article>
                </div>
            </div>
        </section>

        <!-- 毽球文化与百科杂志区 -->
        <ContentSection />

        <!-- 动作分类与 ECharts 知识树 -->
        <QuestionsAndAnswers />

        <!-- 页脚 -->
        <Footer />

        <!-- 返回顶部 -->
        <button
            class="back-to-top-btn"
            :class="{ show: showBackToTop }"
            aria-label="返回顶部"
            @click="backToTop"
        >
            ↑
        </button>
    </div>
</template>

<style scoped lang="scss">
.home-view {
    height: 100vh;
    width: 100vw;
    overflow-y: auto;
    overflow-x: hidden;
    scroll-behavior: smooth;
    background: #0b0f14;
    font-family:
        'PingFang SC', 'HarmonyOS Sans SC', 'Microsoft YaHei', 'Noto Sans SC',
        system-ui, -apple-system, sans-serif;

    .bento-section {
        position: relative;
        overflow: hidden;
        width: 100%;
        background: #f3efe6;
        color: #14181f;
        padding: 88px 56px;

        .bento-bg-aura {
            position: absolute;
            top: -160px;
            right: -120px;
            width: 560px;
            height: 560px;
            border-radius: 50%;
            background: radial-gradient(
                circle,
                rgba(255, 77, 45, 0.085) 0%,
                rgba(0, 229, 160, 0.03) 48%,
                transparent 72%
            );
            pointer-events: none;
            animation: paperAuraFloat 18s ease-in-out infinite alternate;
            will-change: transform;
        }

        .bento-bg-dots {
            position: absolute;
            inset: 0;
            background-image: radial-gradient(rgba(20, 24, 31, 0.065) 1px, transparent 1px);
            background-size: 28px 28px;
            mask-image: linear-gradient(180deg, rgba(0, 0, 0, 0.55) 0%, rgba(0, 0, 0, 0.15) 60%, transparent 100%);
            pointer-events: none;
        }

        .bento-container {
            position: relative;
            z-index: 1;
            max-width: 1380px;
            margin: 0 auto;
            display: flex;
            flex-direction: column;
            gap: 36px;
        }

        .bento-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-end;
            gap: 24px;
            flex-wrap: wrap;

            .bento-kicker {
                display: inline-block;
                font-size: 12px;
                font-weight: 700;
                letter-spacing: 0.16em;
                color: #ff4d2d;
                margin-bottom: 10px;
            }

            h2 {
                margin: 0;
                font-size: clamp(28px, 3vw, 42px);
                font-weight: 800;
                color: #11151c;
                line-height: 1.2;
            }

            p {
                margin: 0;
                max-width: 380px;
                font-size: 14.5px;
                line-height: 1.7;
                color: #5b6472;
            }
        }

        .bento-grid {
            display: grid;
            grid-template-columns: repeat(12, minmax(0, 1fr));
            gap: 20px;
        }

        .bento-card {
            border-radius: 20px;
            padding: 28px;
            cursor: pointer;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            transition:
                transform 0.25s cubic-bezier(0.22, 1, 0.36, 1),
                box-shadow 0.25s ease,
                border-color 0.25s ease;

            &:hover {
                transform: translateY(-4px);

                .card-cta i {
                    transform: translateX(4px);
                }
            }

            .card-top {
                display: flex;
                justify-content: space-between;
                align-items: center;
                margin-bottom: 18px;

                .card-index {
                    font-family: 'DIN Alternate', ui-monospace, monospace;
                    font-size: 22px;
                    font-weight: 700;
                    color: #ff4d2d;
                }

                .card-pill {
                    padding: 4px 10px;
                    border-radius: 999px;
                    font-family: ui-monospace, monospace;
                    font-size: 10.5px;
                    font-weight: 700;
                    letter-spacing: 0.1em;
                    background: rgba(20, 24, 31, 0.07);
                    color: #495362;

                    &.pill-hot {
                        background: rgba(255, 77, 45, 0.18);
                        color: #ff795e;
                    }

                    &.pill-jade {
                        background: rgba(0, 229, 160, 0.14);
                        color: #00e5a0;
                    }
                }
            }

            h3 {
                margin: 0 0 10px;
                font-size: 22px;
                font-weight: 800;
                line-height: 1.3;
            }

            p {
                margin: 0 0 20px;
                font-size: 14px;
                line-height: 1.75;
            }

            .card-cta {
                margin-top: auto;
                display: inline-flex;
                align-items: center;
                gap: 6px;
                font-size: 14px;
                font-weight: 700;
                color: #ff6042;

                i {
                    font-style: normal;
                    transition: transform 0.2s ease;
                }

                &.dark {
                    color: #14181f;
                }
            }
        }

        .card-featured {
            grid-column: span 8;
            background: linear-gradient(145deg, #121822 0%, #0b0f14 100%);
            color: #f5f3ee;
            border: 1px solid rgba(255, 255, 255, 0.12);
            display: grid;
            grid-template-columns: minmax(0, 1.15fr) minmax(240px, 0.95fr);
            gap: 24px;
            align-items: center;
            box-shadow: 0 22px 46px rgba(11, 15, 20, 0.18);

            &:hover {
                border-color: rgba(255, 77, 45, 0.6);
                box-shadow: 0 26px 54px rgba(11, 15, 20, 0.28);
            }

            .featured-left {
                display: flex;
                flex-direction: column;
                height: 100%;

                h3 {
                    color: #ffffff;
                    font-size: 26px;
                    margin-bottom: 18px;
                }
            }

            .feature-tags {
                display: grid;
                grid-template-columns: repeat(2, minmax(0, 1fr));
                gap: 10px;
                margin-bottom: 24px;

                span {
                    padding: 9px 12px;
                    border-radius: 8px;
                    background: rgba(255, 255, 255, 0.055);
                    border: 1px solid rgba(255, 255, 255, 0.1);
                    font-size: 13px;
                    font-weight: 600;
                    color: #d6dde8;
                }
            }

            .featured-right {
                height: 100%;
                min-height: 250px;
                border-radius: 14px;
                background: rgba(255, 255, 255, 0.03);
                border: 1px solid rgba(255, 255, 255, 0.07);
                padding: 12px;
                display: flex;
                flex-direction: column;

                .radar-legend {
                    display: flex;
                    justify-content: flex-end;
                    gap: 14px;
                    font-size: 11.5px;
                    color: #9ba6b7;

                    span {
                        display: inline-flex;
                        align-items: center;
                        gap: 6px;
                    }

                    .dot-vermilion {
                        width: 8px;
                        height: 8px;
                        border-radius: 50%;
                        background: #ff4d2d;
                    }

                    .dot-jade {
                        width: 8px;
                        height: 8px;
                        border-radius: 50%;
                        background: #00e5a0;
                    }
                }

                .radar-canvas {
                    flex: 1;
                    width: 100%;
                    min-height: 220px;
                }
            }
        }

        .card-light {
            grid-column: span 4;
            background: #ffffff;
            color: #14181f;
            border: 1px solid rgba(20, 24, 31, 0.12);

            &:hover {
                border-color: #14181f;
                box-shadow: 0 18px 36px rgba(20, 24, 31, 0.08);
            }

            p {
                color: #5b6472;
            }

            .mini-list {
                display: flex;
                flex-wrap: wrap;
                gap: 8px;
                margin-bottom: 20px;

                span {
                    padding: 5px 10px;
                    border-radius: 6px;
                    background: #f3efe6;
                    font-size: 12px;
                    font-weight: 600;
                    color: #2f3640;
                }
            }

            .ai-preview-chip {
                margin-bottom: 20px;
                padding: 12px 14px;
                border-radius: 10px;
                background: #f7f4ed;
                border: 1px dashed rgba(20, 24, 31, 0.18);
                display: flex;
                flex-direction: column;
                gap: 4px;

                .chip-prompt {
                    font-size: 12.5px;
                    font-weight: 600;
                    color: #14181f;
                }

                .chip-status {
                    font-size: 11.5px;
                    color: #ff4d2d;
                    font-weight: 600;
                }
            }
        }

        .card-ink {
            grid-column: span 4;
            background: #141b24;
            color: #f5f3ee;
            border: 1px solid rgba(255, 255, 255, 0.1);

            &:hover {
                border-color: rgba(0, 229, 160, 0.55);
                box-shadow: 0 20px 42px rgba(11, 15, 20, 0.22);
            }

            h3 {
                color: #ffffff;
                margin-bottom: 14px;
            }

            .ink-tags {
                display: flex;
                flex-wrap: wrap;
                gap: 8px;
                margin-bottom: 18px;

                span {
                    padding: 5px 10px;
                    border-radius: 6px;
                    background: rgba(255, 255, 255, 0.055);
                    border: 1px solid rgba(255, 255, 255, 0.1);
                    font-size: 12px;
                    font-weight: 600;
                    color: #c8d0dc;
                }
            }

            .skeleton-strip {
                margin-bottom: 18px;
                padding: 8px;
                border-radius: 10px;
                background: rgba(0, 0, 0, 0.28);
                border: 1px solid rgba(255, 255, 255, 0.06);

                svg {
                    width: 100%;
                    height: 56px;
                    display: block;

                    .mini-arc-flow {
                        animation: miniArcDash 1.6s linear infinite;
                    }
                }
            }
        }

        .card-accent-paper {
            grid-column: span 4;
            background: linear-gradient(155deg, #fff5f2 0%, #ffffff 100%);
            color: #14181f;
            border: 1px solid rgba(255, 77, 45, 0.28);

            &:hover {
                border-color: #ff4d2d;
                box-shadow: 0 18px 36px rgba(255, 77, 45, 0.12);
            }

            p {
                color: #5b6472;
            }
        }
    }

    .back-to-top-btn {
        position: fixed;
        right: 28px;
        bottom: 28px;
        width: 44px;
        height: 44px;
        border-radius: 12px;
        border: 1px solid rgba(255, 255, 255, 0.18);
        background: #ff4d2d;
        color: #ffffff;
        font-size: 20px;
        font-weight: 700;
        cursor: pointer;
        z-index: 100;
        box-shadow: 0 10px 26px rgba(255, 77, 45, 0.35);
        opacity: 0;
        pointer-events: none;
        transform: translateY(14px);
        transition: all 0.25s ease;

        &.show {
            opacity: 1;
            pointer-events: auto;
            transform: translateY(0);
        }

        &:hover {
            background: #ff6042;
            transform: translateY(-2px);
        }
    }
}

@keyframes paperAuraFloat {
    0% {
        transform: translate3d(0, 0, 0) scale(1);
    }
    100% {
        transform: translate3d(-56px, 42px, 0) scale(1.08);
    }
}

@keyframes miniArcDash {
    from {
        stroke-dashoffset: 14;
    }
    to {
        stroke-dashoffset: 0;
    }
}

@media (prefers-reduced-motion: reduce) {
    .home-view .bento-section .bento-bg-aura,
    .home-view .bento-section .mini-arc-flow {
        animation: none !important;
    }
}

@media (max-width: 1120px) {
    .home-view .bento-section {
        padding: 64px 28px;

        .card-featured {
            grid-column: span 12;
            grid-template-columns: 1fr;
        }

        .card-light,
        .card-ink,
        .card-accent-paper {
            grid-column: span 6;
        }
    }
}

@media (max-width: 680px) {
    .home-view .bento-section {
        padding: 48px 18px;

        .card-light,
        .card-ink,
        .card-accent-paper {
            grid-column: span 12;
        }
    }
}
</style>
