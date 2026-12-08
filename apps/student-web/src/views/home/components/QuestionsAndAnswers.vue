<script setup lang="ts">
import { computed, onMounted, onUnmounted, ref } from 'vue';
import { useRouter } from 'vue-router';
import * as echarts from 'echarts';

const router = useRouter();

interface ActionItem {
    name: string;
    detail: string;
}

interface ActionCategory {
    id: string;
    num: string;
    title: string;
    summary: string;
    items: ActionItem[];
}

const categories: ActionCategory[] = [
    {
        id: 'stance',
        num: '01',
        title: '准备姿势',
        summary: '稳定重心、保持膝踝弹性，是快速启动的第一步。',
        items: [
            {
                name: '左右开位站立',
                detail: '双脚与肩同宽或略宽，重心稍前移，后脚跟微抬，便于左右敏捷启动。',
            },
            {
                name: '前后开位站立',
                detail: '前脚脚尖向前、后脚微内扣，重心落于两脚之间，适合前后纵向移动。',
            },
        ],
    },
    {
        id: 'footwork',
        num: '02',
        title: '步法移动',
        summary: '决定能否抢占最佳击球点的核心移动技术体系。',
        items: [
            { name: '前上步', detail: '向前迈出一步，重心随之上前，快速迎击前方来球。' },
            { name: '后撤步', detail: '向后撤步调整击球距离，应对深区与过顶来球。' },
            { name: '滑步', detail: '双脚平行平移、重心不上下起伏，用于快速横向覆盖。' },
            { name: '交叉步', detail: '一腿交叉于另一腿前后快速变向，大范围补位救球。' },
            { name: '并步', detail: '双脚并拢微调步距，近距离精细找点尤为高效。' },
            { name: '跨步', detail: '大步幅跨出抢占远点，配合伸腿触球或防守。' },
            { name: '转体上步', detail: '伴随躯干转动上步，为侧身进攻与变向蓄力。' },
            { name: '跑动步', detail: '高速奔跑追击远距离落点，衔接后续击球动作。' },
        ],
    },
    {
        id: 'kicking',
        num: '03',
        title: '踢球动作',
        summary: '盘、拐、绷三大核心脚法，构建传控与进攻基础。',
        items: [
            {
                name: '脚内侧踢球（盘踢）',
                detail: '抬大腿、小腿向内甩踢，用足弓内侧击球，稳定性高，适合传控与组织。',
            },
            {
                name: '脚外侧踢球（拐踢）',
                detail: '微侧身、小腿向外甩踢，用脚外侧扫击，适合变向与中长距离出球。',
            },
            {
                name: '脚背踢球（绷踢）',
                detail: '绷脚尖、抖腕发力，用正脚背击球，球速快，适合大力进攻与平抽。',
            },
        ],
    },
    {
        id: 'touching',
        num: '04',
        title: '触球动作',
        summary: '多部位控球与高难度攻防动作，丰富比赛战术变化。',
        items: [
            { name: '单腿 / 双腿触球', detail: '用大腿前段控制球高与方向，衔接二次进攻。' },
            { name: '胸 / 腹部触踢球', detail: '以躯干卸力缓冲，快速调整来球高度与落点。' },
            { name: '头球', detail: '用前额或侧头主动顶击，兼顾网前强攻与救险。' },
            { name: '倒钩球', detail: '背对或侧对球网，抬腿鞭打加速，正脚背凌空重扣。' },
            { name: '脚踏球', detail: '高抬腿后前脚掌下压推击，是极具威胁的网前扣杀。' },
        ],
    },
    {
        id: 'serving',
        num: '05',
        title: '发球动作',
        summary: '每回合先手进攻起点，兼顾落点精准度与球速压迫。',
        items: [
            {
                name: '脚内侧发球',
                detail: '抬大腿带小腿，足弓向前上方送髋推踢，稳、准且落点变化多。',
            },
            {
                name: '正脚背发球',
                detail: '绷脚尖向前上方挑踢，球路平、快、准，压迫对手接发节奏。',
            },
            {
                name: '脚外侧发球',
                detail: '稍侧身用脚外侧发力扫踢，线路刁钻、攻击性强。',
            },
        ],
    },
];

const activeCategoryId = ref(categories[0].id);
const activeCategory = computed(
    () => categories.find((c) => c.id === activeCategoryId.value) ?? categories[0],
);

const chartRef = ref<HTMLElement | null>(null);
let chartInstance: echarts.ECharts | null = null;
let resizeObserver: ResizeObserver | null = null;

const initChart = () => {
    if (!chartRef.value) return;
    chartInstance = echarts.init(chartRef.value);

    import('@/assets/course-center-view/shuttlecock_knowledge.json').then(
        (res) => {
            const data = res.default;
            chartInstance?.setOption({
                backgroundColor: 'transparent',
                tooltip: {
                    trigger: 'item',
                    triggerOn: 'mousemove',
                    backgroundColor: '#141b24',
                    borderColor: 'rgba(255,77,45,0.4)',
                    textStyle: { color: '#f5f3ee', fontSize: 12 },
                },
                series: [
                    {
                        type: 'tree',
                        data: [data],
                        top: '4%',
                        left: '9%',
                        bottom: '4%',
                        right: '24%',
                        symbol: 'circle',
                        symbolSize: 8,
                        initialTreeDepth: 2,
                        orient: 'LR',
                        itemStyle: {
                            color: '#ff4d2d',
                            borderColor: '#ff9e80',
                            borderWidth: 1.5,
                        },
                        lineStyle: {
                            color: 'rgba(255, 255, 255, 0.22)',
                            width: 1.4,
                            curveness: 0.45,
                        },
                        label: {
                            position: 'right',
                            fontSize: 12,
                            color: '#e5e8ee',
                            distance: 6,
                        },
                        leaves: {
                            itemStyle: {
                                color: '#00e5a0',
                                borderColor: '#00e5a0',
                            },
                            label: {
                                position: 'right',
                                color: '#b9c3d1',
                            },
                        },
                        expandAndCollapse: true,
                        animationDuration: 450,
                        animationDurationUpdate: 600,
                    },
                ],
            });
        },
    );
};

onMounted(() => {
    initChart();
    if (chartRef.value) {
        resizeObserver = new ResizeObserver(() => {
            chartInstance?.resize();
        });
        resizeObserver.observe(chartRef.value);
    }
});

onUnmounted(() => {
    resizeObserver?.disconnect();
    chartInstance?.dispose();
    chartInstance = null;
});
</script>

<template>
    <section class="taxonomy-section">
        <div class="taxonomy-bg-aura" aria-hidden="true"></div>
        <div class="taxonomy-container">
            <header class="taxonomy-header">
                <div>
                    <span class="kicker">SKILL TAXONOMY · AI 知识图谱</span>
                    <h2>毽球五大基本动作分类与交互式知识树</h2>
                </div>
                <button
                    class="ai-ask-btn"
                    @click="router.push({ name: 'aiLearnFriendView' })"
                >
                    启动 AI 学习伴侣深度提问 →
                </button>
            </header>

            <div class="taxonomy-grid">
                <div class="taxonomy-left">
                    <div class="cat-tabs" role="tablist">
                        <button
                            v-for="cat in categories"
                            :key="cat.id"
                            role="tab"
                            :aria-selected="cat.id === activeCategory.id"
                            class="cat-tab"
                            :class="{ active: cat.id === activeCategory.id }"
                            @click="activeCategoryId = cat.id"
                        >
                            <span class="cat-num">{{ cat.num }}</span>
                            <span>{{ cat.title }}</span>
                        </button>
                    </div>

                    <div class="cat-banner">
                        <strong>{{ activeCategory.title }}</strong>
                        <p>{{ activeCategory.summary }}</p>
                    </div>

                    <div class="cue-cards">
                        <div
                            v-for="item in activeCategory.items"
                            :key="item.name"
                            class="cue-card"
                        >
                            <div class="cue-title">
                                <span class="cue-dot"></span>
                                {{ item.name }}
                            </div>
                            <p>{{ item.detail }}</p>
                        </div>
                    </div>
                </div>

                <div class="taxonomy-right">
                    <div class="tree-header">
                        <span class="tree-tag">INTERACTIVE MINDMAP</span>
                        <span class="tree-hint">点击节点展开 / 收起分支</span>
                    </div>
                    <div ref="chartRef" class="tree-canvas"></div>
                </div>
            </div>
        </div>
    </section>
</template>

<style scoped lang="scss">
.taxonomy-section {
    position: relative;
    overflow: hidden;
    width: 100%;
    background: #f5f2eb;
    color: #14181f;
    padding: 88px 56px;

    .taxonomy-bg-aura {
        position: absolute;
        left: -120px;
        bottom: -140px;
        width: 520px;
        height: 520px;
        border-radius: 50%;
        background: radial-gradient(
            circle,
            rgba(0, 229, 160, 0.08) 0%,
            rgba(255, 77, 45, 0.045) 48%,
            transparent 72%
        );
        pointer-events: none;
        animation: taxonomyAuraDrift 20s ease-in-out infinite alternate;
        will-change: transform;
    }

    .taxonomy-container {
        position: relative;
        z-index: 1;
        max-width: 1380px;
        margin: 0 auto;
        display: flex;
        flex-direction: column;
        gap: 32px;
    }

    .taxonomy-header {
        display: flex;
        justify-content: space-between;
        align-items: flex-end;
        gap: 24px;
        flex-wrap: wrap;

        .kicker {
            display: inline-block;
            font-size: 12px;
            font-weight: 700;
            letter-spacing: 0.16em;
            color: #ff4d2d;
            margin-bottom: 8px;
        }

        h2 {
            margin: 0;
            font-size: clamp(26px, 2.8vw, 38px);
            font-weight: 800;
            color: #11151c;
        }

        .ai-ask-btn {
            padding: 12px 22px;
            border-radius: 10px;
            border: 1.5px solid #14181f;
            background: #14181f;
            color: #ffffff;
            font-size: 14px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.2s ease;

            &:hover {
                background: #ff4d2d;
                border-color: #ff4d2d;
                transform: translateY(-2px);
            }
        }
    }

    .taxonomy-grid {
        display: grid;
        grid-template-columns: minmax(0, 1.05fr) minmax(0, 0.95fr);
        gap: 28px;
        align-items: stretch;
    }

    .taxonomy-left {
        display: flex;
        flex-direction: column;
        gap: 16px;
    }

    .cat-tabs {
        display: flex;
        flex-wrap: wrap;
        gap: 8px;

        .cat-tab {
            display: inline-flex;
            align-items: center;
            gap: 7px;
            padding: 10px 15px;
            border-radius: 999px;
            border: 1px solid rgba(20, 24, 31, 0.16);
            background: #ffffff;
            color: #3c4554;
            font-size: 13px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.2s ease;

            .cat-num {
                font-family: 'DIN Alternate', ui-monospace, monospace;
                color: #8c95a3;
            }

            &:hover {
                border-color: #14181f;
                color: #14181f;
            }

            &.active {
                background: #14181f;
                border-color: #14181f;
                color: #ffffff;

                .cat-num {
                    color: #ff6042;
                }
            }
        }
    }

    .cat-banner {
        padding: 16px 20px;
        border-radius: 14px;
        background: #ffffff;
        border-left: 4px solid #ff4d2d;
        border-top: 1px solid rgba(20, 24, 31, 0.08);
        border-right: 1px solid rgba(20, 24, 31, 0.08);
        border-bottom: 1px solid rgba(20, 24, 31, 0.08);

        strong {
            display: block;
            font-size: 16px;
            color: #14181f;
            margin-bottom: 4px;
        }

        p {
            margin: 0;
            font-size: 13.5px;
            color: #5c6573;
            line-height: 1.6;
        }
    }

    .cue-cards {
        display: grid;
        grid-template-columns: repeat(2, minmax(0, 1fr));
        gap: 12px;

        .cue-card {
            background: #ffffff;
            border: 1px solid rgba(20, 24, 31, 0.1);
            border-radius: 14px;
            padding: 16px 18px;
            transition:
                border-color 0.2s ease,
                transform 0.2s ease;

            &:hover {
                border-color: rgba(255, 77, 45, 0.55);
                transform: translateY(-2px);
            }

            .cue-title {
                display: flex;
                align-items: center;
                gap: 8px;
                font-size: 15px;
                font-weight: 700;
                color: #14181f;
                margin-bottom: 8px;

                .cue-dot {
                    width: 7px;
                    height: 7px;
                    border-radius: 50%;
                    background: #ff4d2d;
                    flex-shrink: 0;
                }
            }

            p {
                margin: 0;
                font-size: 13px;
                line-height: 1.65;
                color: #596270;
            }
        }
    }

    .taxonomy-right {
        border-radius: 20px;
        background: #0e131a;
        border: 1px solid rgba(20, 24, 31, 0.2);
        padding: 20px 22px;
        display: flex;
        flex-direction: column;
        min-height: 440px;

        .tree-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding-bottom: 12px;
            border-bottom: 1px solid rgba(255, 255, 255, 0.08);
            margin-bottom: 10px;

            .tree-tag {
                font-family: ui-monospace, monospace;
                font-size: 11px;
                font-weight: 700;
                letter-spacing: 0.12em;
                color: #00e5a0;
            }

            .tree-hint {
                font-size: 12px;
                color: #838f9f;
            }
        }

        .tree-canvas {
            flex: 1;
            width: 100%;
            min-height: 370px;
        }
    }
}

@keyframes taxonomyAuraDrift {
    0% {
        transform: translate3d(0, 0, 0) scale(1);
    }
    100% {
        transform: translate3d(64px, -38px, 0) scale(1.07);
    }
}

@media (prefers-reduced-motion: reduce) {
    .taxonomy-section .taxonomy-bg-aura {
        animation: none !important;
    }
}

@media (max-width: 1080px) {
    .taxonomy-section {
        padding: 64px 28px;

        .taxonomy-grid {
            grid-template-columns: 1fr;
        }
    }
}

@media (max-width: 640px) {
    .taxonomy-section {
        padding: 48px 18px;

        .cue-cards {
            grid-template-columns: 1fr;
        }
    }
}
</style>
