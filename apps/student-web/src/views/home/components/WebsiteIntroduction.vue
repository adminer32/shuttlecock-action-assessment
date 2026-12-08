<script setup lang="ts">
import { computed, ref } from 'vue';
import { useRouter } from 'vue-router';
import KineticCourtCanvas from './KineticCourtCanvas.vue';

const emits = defineEmits<{
    (e: 'scrollToModules'): void;
}>();

const router = useRouter();

interface MoveTelemetry {
    id: string;
    name: string;
    en: string;
    contact: string;
    angle: string;
    tempo: string;
    stability: number;
    pathD: string;
    peakX: number;
    peakY: number;
    ballX: number;
    ballY: number;
    joints: { label: string; value: number }[];
    tip: string;
}

const moves: MoveTelemetry[] = [
    {
        id: 'panti',
        name: '盘踢 · 脚内侧',
        en: 'INSIDE INSTEP',
        contact: '内足弓平面',
        angle: '68°',
        tempo: '54 次/分',
        stability: 94,
        pathD: 'M 42 186 Q 150 28 286 156',
        peakX: 156,
        peakY: 96,
        ballX: 212,
        ballY: 106,
        joints: [
            { label: '髋关节外展', value: 88 },
            { label: '膝关节缓冲', value: 92 },
            { label: '踝关节锁紧', value: 95 },
            { label: '重心稳定性', value: 91 },
        ],
        tip: '抬大腿带小腿内摆，击球瞬间足弓端平，支撑膝微屈稳住躯干。',
    },
    {
        id: 'keti',
        name: '磕踢 · 膝部触球',
        en: 'KNEE LIFT',
        contact: '大腿前中段',
        angle: '82°',
        tempo: '48 次/分',
        stability: 90,
        pathD: 'M 46 184 Q 146 16 266 164',
        peakX: 148,
        peakY: 88,
        ballX: 162,
        ballY: 84,
        joints: [
            { label: '髋关节屈曲', value: 94 },
            { label: '膝关节上提', value: 89 },
            { label: '核心收紧度', value: 87 },
            { label: '落地平衡度', value: 90 },
        ],
        tip: '大腿上提至与地面近水平，避免小腿前甩导致球路前冲失控。',
    },
    {
        id: 'guaiti',
        name: '拐踢 · 脚外侧',
        en: 'OUTSIDE SWEEP',
        contact: '脚外侧边缘',
        angle: '61°',
        tempo: '44 次/分',
        stability: 86,
        pathD: 'M 38 180 Q 178 46 296 144',
        peakX: 174,
        peakY: 104,
        ballX: 236,
        ballY: 112,
        joints: [
            { label: '髋关节内旋', value: 85 },
            { label: '膝关节侧摆', value: 88 },
            { label: '踝关节控制', value: 84 },
            { label: '侧向变线度', value: 93 },
        ],
        tip: '微侧身让出击球空间，小腿由内向外果断扫踢，适合大角度变线。',
    },
    {
        id: 'bengti',
        name: '绷踢 · 正脚背',
        en: 'INSTEP DRIVE',
        contact: '正脚背前段',
        angle: '52°',
        tempo: '60 次/分',
        stability: 89,
        pathD: 'M 34 188 Q 168 54 304 128',
        peakX: 176,
        peakY: 108,
        ballX: 254,
        ballY: 108,
        joints: [
            { label: '髋关节送髋', value: 91 },
            { label: '膝关节鞭打', value: 96 },
            { label: '踝关节绷直', value: 93 },
            { label: '击球爆发力', value: 95 },
        ],
        tip: '脚尖充分绷直、抖动脚腕瞬间发力，适合平快进攻与精准挑球。',
    },
];

const activeMoveId = ref(moves[0].id);
const activeMove = computed(
    () => moves.find((m) => m.id === activeMoveId.value) ?? moves[0],
);

const pointerX = ref(62);
const pointerY = ref(38);
const mousePxX = ref(0);
const mousePxY = ref(0);
const pointerActive = ref(false);

const onHeroPointerMove = (e: PointerEvent) => {
    if (e.pointerType !== 'mouse') return;
    const el = e.currentTarget as HTMLElement | null;
    if (!el) return;
    const rect = el.getBoundingClientRect();
    if (!rect.width || !rect.height) return;
    mousePxX.value = e.clientX - rect.left;
    mousePxY.value = e.clientY - rect.top;
    pointerX.value = Math.round((mousePxX.value / rect.width) * 1000) / 10;
    pointerY.value = Math.round((mousePxY.value / rect.height) * 1000) / 10;
    pointerActive.value = true;
};

const onHeroPointerLeave = () => {
    pointerActive.value = false;
};

const loopSteps = [
    {
        num: '01',
        label: '智慧课堂',
        sub: '课程体系 · 回放',
        routeName: 'SmartClassView',
    },
    {
        num: '02',
        label: '3D 示范',
        sub: '多维视角 · 骨骼',
        routeName: 'motionDemoView',
    },
    {
        num: '03',
        label: 'AI 评估',
        sub: '姿态比对 · 评分',
        routeName: 'motionAssessmentView',
    },
];
</script>

<template>
    <section
        class="hero-stage"
        :style="{
            '--mx': `${pointerX}%`,
            '--my': `${pointerY}%`,
        }"
        @pointermove="onHeroPointerMove"
        @pointerleave="onHeroPointerLeave"
    >
        <KineticCourtCanvas
            :mouse-x="mousePxX"
            :mouse-y="mousePxY"
            :mouse-active="pointerActive"
        />
        <div class="ambient-glow" aria-hidden="true"></div>
        <div class="ambient-glow-secondary" aria-hidden="true"></div>
        <div
            class="cursor-aura"
            :class="{ active: pointerActive }"
            aria-hidden="true"
        ></div>

        <!-- 背景羽迹弧线与微光监测点 -->
        <svg
            class="hero-bg-arcs"
            viewBox="0 0 1440 820"
            preserveAspectRatio="xMidYMid slice"
            aria-hidden="true"
        >
            <defs>
                <linearGradient id="heroBgArc1" x1="0%" y1="100%" x2="100%" y2="0%">
                    <stop offset="0%" stop-color="#00e5a0" stop-opacity="0" />
                    <stop offset="45%" stop-color="#00e5a0" stop-opacity="0.45" />
                    <stop offset="78%" stop-color="#ff4d2d" stop-opacity="0.55" />
                    <stop offset="100%" stop-color="#ff4d2d" stop-opacity="0" />
                </linearGradient>
                <linearGradient id="heroBgArc2" x1="100%" y1="100%" x2="0%" y2="0%">
                    <stop offset="0%" stop-color="#ff4d2d" stop-opacity="0" />
                    <stop offset="50%" stop-color="#ff795e" stop-opacity="0.35" />
                    <stop offset="100%" stop-color="#00e5a0" stop-opacity="0" />
                </linearGradient>
            </defs>

            <!-- 静态底轨 -->
            <path
                d="M -60 680 Q 460 120 1500 320"
                fill="none"
                stroke="rgba(255,255,255,0.045)"
                stroke-width="1.2"
                stroke-dasharray="5 7"
            />
            <path
                d="M -40 420 Q 720 40 1520 620"
                fill="none"
                stroke="rgba(255,255,255,0.035)"
                stroke-width="1"
            />

            <!-- 流动羽迹流光 -->
            <path
                class="bg-arc-stream stream-a"
                d="M -60 680 Q 460 120 1500 320"
                fill="none"
                stroke="url(#heroBgArc1)"
                stroke-width="2"
                stroke-linecap="round"
            />
            <path
                class="bg-arc-stream stream-b"
                d="M -40 420 Q 720 40 1520 620"
                fill="none"
                stroke="url(#heroBgArc2)"
                stroke-width="1.6"
                stroke-linecap="round"
            />

            <!-- 场地同心微环 -->
            <circle
                class="court-ring ring-1"
                cx="1160"
                cy="210"
                r="170"
                fill="none"
                stroke="rgba(255, 77, 45, 0.09)"
                stroke-width="1"
                stroke-dasharray="4 8"
            />
            <circle
                class="court-ring ring-2"
                cx="220"
                cy="660"
                r="140"
                fill="none"
                stroke="rgba(0, 229, 160, 0.08)"
                stroke-width="1"
                stroke-dasharray="3 9"
            />

            <!-- 悬浮微光坐标点 -->
            <g class="bg-nodes">
                <circle class="bg-node n1" cx="260" cy="210" r="2.2" fill="#00e5a0" />
                <circle class="bg-node n2" cx="620" cy="148" r="2.6" fill="#ff4d2d" />
                <circle class="bg-node n3" cx="980" cy="175" r="2" fill="#f5f3ee" />
                <circle class="bg-node n4" cx="1290" cy="520" r="2.4" fill="#00e5a0" />
                <circle class="bg-node n5" cx="440" cy="640" r="2" fill="#ff795e" />
            </g>
        </svg>

        <div class="hero-inner">
            <div class="hero-left">
                <div class="eyebrow">
                    <span class="live-dot"></span>
                    <span>LINGKONG LAB · AI KINETIC STUDIO</span>
                </div>

                <h1 class="hero-headline">
                    <span class="line-primary">以智驭羽</span>
                    <span class="line-accent">重塑毽球训练闭环</span>
                </h1>

                <div class="hero-pillars">
                    <span class="pillar-chip"><i class="p-dot v"></i>系统课程体系</span>
                    <span class="pillar-chip"><i class="p-dot j"></i>3D 骨骼拆解</span>
                    <span class="pillar-chip"><i class="p-dot v"></i>AI 姿态评分</span>
                    <span class="pillar-chip"><i class="p-dot j"></i>定制训练计划</span>
                </div>

                <div class="cta-row">
                    <button
                        class="btn-vermilion"
                        @click="router.push({ name: 'motionAssessmentView' })"
                    >
                        <span>进入 AI 动作评估</span>
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2">
                            <path d="M5 12h14M13 5l7 7-7 7" />
                        </svg>
                    </button>

                    <button
                        class="btn-outline"
                        @click="router.push({ name: 'SmartClassView' })"
                    >
                        进入智慧课堂
                    </button>

                    <button class="btn-text" @click="emits('scrollToModules')">
                        浏览功能矩阵 ↓
                    </button>
                </div>

                <div class="loop-strip">
                    <button
                        v-for="step in loopSteps"
                        :key="step.num"
                        class="loop-card"
                        @click="router.push({ name: step.routeName })"
                    >
                        <span class="loop-num">{{ step.num }}</span>
                        <strong class="loop-label">{{ step.label }}</strong>
                        <span class="loop-arrow">↗</span>
                    </button>
                </div>
            </div>

            <div class="hero-right">
                <div class="telemetry-panel">
                    <div class="panel-topbar">
                        <div class="panel-title-wrap">
                            <span class="badge-tag">LIVE KINEMATICS</span>
                            <span class="panel-code">{{ activeMove.en }}</span>
                        </div>
                        <span class="stability-pill">
                            综合稳定度 <b>{{ activeMove.stability }}</b>
                        </span>
                    </div>

                    <div class="move-switcher" role="tablist">
                        <button
                            v-for="m in moves"
                            :key="m.id"
                            role="tab"
                            :aria-selected="m.id === activeMove.id"
                            class="move-tab"
                            :class="{ active: m.id === activeMove.id }"
                            @click="activeMoveId = m.id"
                        >
                            {{ m.name.split(' · ')[0] }}
                        </button>
                    </div>

                    <div class="trajectory-viewport">
                        <svg viewBox="0 0 340 210" class="trajectory-svg">
                            <defs>
                                <linearGradient id="trajGrad" x1="0%" y1="100%" x2="100%" y2="0%">
                                    <stop offset="0%" stop-color="#00e5a0" />
                                    <stop offset="55%" stop-color="#ff6b4a" />
                                    <stop offset="100%" stop-color="#ff4d2d" />
                                </linearGradient>
                                <filter id="glowBall" x="-50%" y="-50%" width="200%" height="200%">
                                    <feGaussianBlur stdDeviation="4" result="blur" />
                                    <feMerge>
                                        <feMergeNode in="blur" />
                                        <feMergeNode in="SourceGraphic" />
                                    </feMerge>
                                </filter>
                            </defs>

                            <!-- Court baseline & net -->
                            <line x1="20" y1="188" x2="320" y2="188" stroke="rgba(255,255,255,0.16)" stroke-width="1" />
                            <line x1="170" y1="115" x2="170" y2="188" stroke="rgba(255,255,255,0.28)" stroke-width="1.5" stroke-dasharray="4 3" />
                            <text x="176" y="182" fill="rgba(255,255,255,0.38)" font-size="9" font-family="monospace">NET 1.60M</text>

                            <!-- Grid ticks -->
                            <line x1="20" y1="140" x2="320" y2="140" stroke="rgba(255,255,255,0.05)" stroke-width="1" />
                            <line x1="20" y1="92" x2="320" y2="92" stroke="rgba(255,255,255,0.05)" stroke-width="1" />
                            <line x1="20" y1="44" x2="320" y2="44" stroke="rgba(255,255,255,0.05)" stroke-width="1" />

                            <!-- Parabolic flight arc -->
                            <path
                                :d="activeMove.pathD"
                                fill="none"
                                stroke="url(#trajGrad)"
                                stroke-width="2.5"
                                stroke-dasharray="6 5"
                                class="flight-path"
                            />

                            <!-- Launch origin reticle -->
                            <circle cx="42" cy="184" r="10" fill="rgba(0,229,160,0.12)" stroke="#00e5a0" stroke-width="1.2" />
                            <circle cx="42" cy="184" r="3" fill="#00e5a0" />

                            <!-- Apex marker -->
                            <circle :cx="activeMove.peakX" :cy="activeMove.peakY" r="3.5" fill="#ffffff" opacity="0.7" />
                            <line
                                :x1="activeMove.peakX"
                                :y1="activeMove.peakY"
                                :x2="activeMove.peakX"
                                y2="188"
                                stroke="rgba(255,255,255,0.12)"
                                stroke-dasharray="2 3"
                            />

                            <!-- Shuttlecock marker -->
                            <g :transform="`translate(${activeMove.ballX}, ${activeMove.ballY})`" filter="url(#glowBall)" class="shuttle-marker">
                                <g class="shuttle-bob">
                                    <polygon points="0,-13 -7,-2 0,-5 7,-2" fill="#ff4d2d" opacity="0.92" />
                                    <polygon points="0,-11 -4,-1 4,-1" fill="#ff9e80" />
                                    <circle cx="0" cy="2" r="4.2" fill="#f5f3ee" stroke="#ff4d2d" stroke-width="1.5" />
                                </g>
                            </g>

                            <!-- HUD corner coordinates -->
                            <text x="22" y="22" fill="rgba(255,255,255,0.45)" font-size="9.5" font-family="monospace">
                                {{ activeMove.name }}
                            </text>
                            <text x="252" y="22" fill="#00e5a0" font-size="9.5" font-family="monospace">
                                ANGLE {{ activeMove.angle }}
                            </text>
                        </svg>
                    </div>

                    <div class="metric-trio">
                        <div class="metric-cell">
                            <span class="m-label">触球部位</span>
                            <strong class="m-val">{{ activeMove.contact }}</strong>
                        </div>
                        <div class="metric-cell">
                            <span class="m-label">出球仰角</span>
                            <strong class="m-val mono">{{ activeMove.angle }}</strong>
                        </div>
                        <div class="metric-cell">
                            <span class="m-label">推荐节奏</span>
                            <strong class="m-val mono">{{ activeMove.tempo }}</strong>
                        </div>
                    </div>

                    <div class="joint-bars">
                        <div
                            v-for="joint in activeMove.joints"
                            :key="joint.label"
                            class="joint-row"
                        >
                            <div class="joint-meta">
                                <span>{{ joint.label }}</span>
                                <span class="mono">{{ joint.value }}%</span>
                            </div>
                            <div class="bar-track">
                                <div
                                    class="bar-fill"
                                    :style="{ width: `${joint.value}%` }"
                                ></div>
                            </div>
                        </div>
                    </div>

                    <p class="coach-cue">
                        <span class="cue-tag">动作要领</span>
                        {{ activeMove.tip }}
                    </p>
                </div>
            </div>
        </div>
    </section>
</template>

<style scoped lang="scss">
.hero-stage {
    position: relative;
    min-height: calc(100vh - $header-height);
    width: 100%;
    background: #0b0f14;
    color: #f5f3ee;
    overflow: hidden;
    display: flex;
    align-items: center;
    padding: 48px 56px 64px;

    .ambient-glow {
        position: absolute;
        top: -140px;
        right: -90px;
        width: 660px;
        height: 660px;
        border-radius: 50%;
        background: radial-gradient(
            circle,
            rgba(255, 77, 45, 0.22) 0%,
            rgba(0, 229, 160, 0.065) 48%,
            transparent 72%
        );
        pointer-events: none;
        animation: orbDriftPrimary 16s ease-in-out infinite alternate;
        will-change: transform, opacity;
    }

    .ambient-glow-secondary {
        position: absolute;
        bottom: -180px;
        left: -120px;
        width: 560px;
        height: 560px;
        border-radius: 50%;
        background: radial-gradient(
            circle,
            rgba(0, 229, 160, 0.12) 0%,
            rgba(255, 77, 45, 0.05) 45%,
            transparent 70%
        );
        pointer-events: none;
        animation: orbDriftSecondary 20s ease-in-out infinite alternate;
        will-change: transform, opacity;
    }

    .cursor-aura {
        position: absolute;
        inset: 0;
        background: radial-gradient(
            420px circle at var(--mx, 62%) var(--my, 38%),
            rgba(255, 77, 45, 0.095) 0%,
            rgba(0, 229, 160, 0.03) 38%,
            transparent 72%
        );
        opacity: 0;
        transition: opacity 0.45s ease;
        pointer-events: none;

        &.active {
            opacity: 1;
        }
    }

    .hero-bg-arcs {
        position: absolute;
        inset: 0;
        width: 100%;
        height: 100%;
        z-index: 1;
        pointer-events: none;
        opacity: 0.72;

        .bg-arc-stream {
            stroke-dasharray: 220 1480;
            stroke-dashoffset: 1700;
        }

        .stream-a {
            animation: arcStreamFlow 9.5s cubic-bezier(0.4, 0, 0.2, 1) infinite;
        }

        .stream-b {
            stroke-dasharray: 180 1560;
            stroke-dashoffset: 1740;
            animation: arcStreamFlow 13s cubic-bezier(0.4, 0, 0.2, 1) infinite;
            animation-delay: -4.2s;
        }

        .court-ring {
            transform-box: fill-box;
            transform-origin: center;
        }

        .ring-1 {
            animation: slowSpin 48s linear infinite;
        }

        .ring-2 {
            animation: slowSpinReverse 56s linear infinite;
        }

        .bg-node {
            opacity: 0.22;
            animation: nodeTwinkle 5.5s ease-in-out infinite;
        }

        .n1 {
            animation-delay: 0s;
        }

        .n2 {
            animation-delay: -1.4s;
        }

        .n3 {
            animation-delay: -2.8s;
        }

        .n4 {
            animation-delay: -4.1s;
        }

        .n5 {
            animation-delay: -0.9s;
        }
    }

    .hero-inner {
        position: relative;
        z-index: 2;
        width: 100%;
        max-width: 1380px;
        margin: 0 auto;
        display: grid;
        grid-template-columns: minmax(0, 1.18fr) minmax(360px, 0.88fr);
        gap: 56px;
        align-items: center;
    }

    .hero-left {
        display: flex;
        flex-direction: column;
        gap: 28px;
    }

    .eyebrow {
        display: inline-flex;
        align-items: center;
        gap: 10px;
        width: fit-content;
        padding: 7px 14px;
        border: 1px solid rgba(255, 255, 255, 0.14);
        border-radius: 999px;
        background: rgba(255, 255, 255, 0.04);
        font-size: 12px;
        letter-spacing: 0.14em;
        font-weight: 600;
        color: #c8d0dc;

        .live-dot {
            width: 8px;
            height: 8px;
            border-radius: 50%;
            background: #00e5a0;
            box-shadow: 0 0 10px #00e5a0;
            animation: liveDotPulse 2.4s ease-in-out infinite;
        }
    }

    .hero-headline {
        margin: 0;
        display: flex;
        flex-direction: column;
        gap: 8px;
        line-height: 1.08;

        .line-primary {
            font-size: clamp(44px, 5.2vw, 76px);
            font-weight: 800;
            letter-spacing: 0.06em;
            color: #ffffff;
            font-family: 'Songti SC', 'STSong', 'Noto Serif SC', Georgia, serif;
        }

        .line-accent {
            font-size: clamp(32px, 3.6vw, 52px);
            font-weight: 800;
            letter-spacing: -0.01em;
            background: linear-gradient(95deg, #ff4d2d 0%, #ff8559 55%, #f5f3ee 100%);
            -webkit-background-clip: text;
            background-clip: text;
            color: transparent;
        }
    }

    .hero-pillars {
        display: flex;
        flex-wrap: wrap;
        gap: 10px;
        max-width: 580px;

        .pillar-chip {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 8px 14px;
            border-radius: 10px;
            border: 1px solid rgba(255, 255, 255, 0.1);
            background: rgba(255, 255, 255, 0.04);
            font-size: 13.5px;
            font-weight: 600;
            color: #d6dde8;

            .p-dot {
                width: 6px;
                height: 6px;
                border-radius: 50%;
                flex-shrink: 0;

                &.v {
                    background: #ff4d2d;
                }

                &.j {
                    background: #00e5a0;
                }
            }
        }
    }

    .cta-row {
        display: flex;
        flex-wrap: wrap;
        align-items: center;
        gap: 14px;
    }

    .btn-vermilion {
        display: inline-flex;
        align-items: center;
        gap: 10px;
        padding: 14px 28px;
        border: none;
        border-radius: 10px;
        background: #ff4d2d;
        color: #fff;
        font-size: 15px;
        font-weight: 700;
        cursor: pointer;
        transition:
            transform 0.2s ease,
            background-color 0.2s ease,
            box-shadow 0.2s ease;

        svg {
            width: 18px;
            height: 18px;
            transition: transform 0.2s ease;
        }

        &:hover {
            background: #ff6042;
            transform: translateY(-2px);
            box-shadow: 0 12px 30px rgba(255, 77, 45, 0.35);

            svg {
                transform: translateX(4px);
            }
        }
    }

    .btn-outline {
        padding: 14px 24px;
        border-radius: 10px;
        border: 1px solid rgba(255, 255, 255, 0.22);
        background: rgba(255, 255, 255, 0.04);
        color: #f5f3ee;
        font-size: 15px;
        font-weight: 600;
        cursor: pointer;
        transition:
            border-color 0.2s ease,
            background-color 0.2s ease;

        &:hover {
            border-color: rgba(255, 255, 255, 0.5);
            background: rgba(255, 255, 255, 0.1);
        }
    }

    .btn-text {
        padding: 12px 14px;
        border: none;
        background: transparent;
        color: #93a0b2;
        font-size: 14px;
        font-weight: 500;
        cursor: pointer;
        transition: color 0.2s ease;

        &:hover {
            color: #ffffff;
        }
    }

    .loop-strip {
        margin-top: 12px;
        display: grid;
        grid-template-columns: repeat(3, minmax(0, 1fr));
        gap: 12px;
    }

    .loop-card {
        display: flex;
        align-items: center;
        gap: 10px;
        padding: 13px 14px;
        border-radius: 12px;
        border: 1px solid rgba(255, 255, 255, 0.1);
        background: rgba(255, 255, 255, 0.03);
        color: inherit;
        text-align: left;
        cursor: pointer;
        transition:
            border-color 0.2s ease,
            background-color 0.2s ease,
            transform 0.2s ease;

        &:hover {
            border-color: rgba(255, 77, 45, 0.65);
            background: rgba(255, 77, 45, 0.08);
            transform: translateY(-2px);

            .loop-arrow {
                color: #ff4d2d;
                transform: translate(2px, -2px);
            }
        }

        .loop-num {
            font-family: 'DIN Alternate', 'Bahnschrift', ui-monospace, monospace;
            font-size: 19px;
            font-weight: 700;
            color: #ff4d2d;
        }

        .loop-label {
            font-size: 14.5px;
            font-weight: 600;
            color: #f5f3ee;
            white-space: nowrap;
        }

        .loop-arrow {
            margin-left: auto;
            font-size: 15px;
            color: #6f7a8b;
            transition: all 0.2s ease;
        }
    }

    .telemetry-panel {
        background: linear-gradient(165deg, #141b24 0%, #0e131a 100%);
        border: 1px solid rgba(255, 255, 255, 0.12);
        border-radius: 20px;
        padding: 22px;
        box-shadow: 0 28px 64px rgba(0, 0, 0, 0.5);
        display: flex;
        flex-direction: column;
        gap: 16px;
    }

    .panel-topbar {
        display: flex;
        align-items: center;
        justify-content: space-between;
        gap: 12px;

        .panel-title-wrap {
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .badge-tag {
            padding: 4px 8px;
            border-radius: 6px;
            background: rgba(255, 77, 45, 0.16);
            color: #ff795e;
            font-size: 11px;
            font-weight: 700;
            letter-spacing: 0.08em;
        }

        .panel-code {
            font-family: ui-monospace, monospace;
            font-size: 11px;
            color: #7d899b;
            letter-spacing: 0.08em;
        }

        .stability-pill {
            font-size: 12px;
            color: #9ba6b7;

            b {
                color: #00e5a0;
                font-family: 'DIN Alternate', ui-monospace, monospace;
                font-size: 16px;
                margin-left: 4px;
            }
        }
    }

    .move-switcher {
        display: grid;
        grid-template-columns: repeat(4, 1fr);
        gap: 6px;
        background: rgba(255, 255, 255, 0.04);
        padding: 4px;
        border-radius: 10px;
        border: 1px solid rgba(255, 255, 255, 0.06);

        .move-tab {
            padding: 8px 6px;
            border: none;
            border-radius: 7px;
            background: transparent;
            color: #8f9bad;
            font-size: 13px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.2s ease;

            &:hover {
                color: #ffffff;
            }

            &.active {
                background: #ff4d2d;
                color: #ffffff;
            }
        }
    }

    .trajectory-viewport {
        border-radius: 12px;
        background: #0a0e14;
        border: 1px solid rgba(255, 255, 255, 0.07);
        padding: 6px;

        .trajectory-svg {
            width: 100%;
            height: auto;
            display: block;

            .flight-path {
                transition: d 0.35s ease;
                animation: flightDashFlow 1.8s linear infinite;
            }

            .shuttle-marker {
                transition: transform 0.45s cubic-bezier(0.22, 1, 0.36, 1);
            }

            .shuttle-bob {
                animation: shuttleFloat 2.8s ease-in-out infinite;
            }
        }
    }

    .metric-trio {
        display: grid;
        grid-template-columns: repeat(3, 1fr);
        gap: 8px;

        .metric-cell {
            padding: 10px 12px;
            border-radius: 10px;
            background: rgba(255, 255, 255, 0.035);
            border: 1px solid rgba(255, 255, 255, 0.06);
            display: flex;
            flex-direction: column;
            gap: 4px;

            .m-label {
                font-size: 11px;
                color: #7c8798;
            }

            .m-val {
                font-size: 14px;
                color: #f5f3ee;
                font-weight: 700;
            }
        }
    }

    .joint-bars {
        display: flex;
        flex-direction: column;
        gap: 9px;

        .joint-row {
            display: flex;
            flex-direction: column;
            gap: 4px;

            .joint-meta {
                display: flex;
                justify-content: space-between;
                font-size: 12px;
                color: #b7c0ce;
            }

            .bar-track {
                height: 6px;
                border-radius: 999px;
                background: rgba(255, 255, 255, 0.08);
                overflow: hidden;

                .bar-fill {
                    height: 100%;
                    border-radius: 999px;
                    background: linear-gradient(90deg, #00e5a0 0%, #ff4d2d 100%);
                    transition: width 0.4s cubic-bezier(0.22, 1, 0.36, 1);
                }
            }
        }
    }

    .coach-cue {
        margin: 0;
        padding: 12px 14px;
        border-radius: 10px;
        background: rgba(0, 229, 160, 0.07);
        border-left: 3px solid #00e5a0;
        font-size: 13px;
        line-height: 1.65;
        color: #cfd7e3;

        .cue-tag {
            display: inline-block;
            margin-right: 8px;
            font-weight: 700;
            color: #00e5a0;
        }
    }

    .mono {
        font-family: 'DIN Alternate', 'Bahnschrift', ui-monospace, monospace;
        font-variant-numeric: tabular-nums;
    }
}

@keyframes orbDriftPrimary {
    0% {
        transform: translate3d(0, 0, 0) scale(1);
        opacity: 0.85;
    }
    50% {
        transform: translate3d(-44px, 32px, 0) scale(1.09);
        opacity: 1;
    }
    100% {
        transform: translate3d(-18px, -24px, 0) scale(0.95);
        opacity: 0.82;
    }
}

@keyframes orbDriftSecondary {
    0% {
        transform: translate3d(0, 0, 0) scale(0.96);
        opacity: 0.72;
    }
    50% {
        transform: translate3d(48px, -28px, 0) scale(1.08);
        opacity: 0.96;
    }
    100% {
        transform: translate3d(20px, 24px, 0) scale(1);
        opacity: 0.78;
    }
}

@keyframes arcStreamFlow {
    0% {
        stroke-dashoffset: 1700;
        opacity: 0;
    }
    12% {
        opacity: 1;
    }
    78% {
        opacity: 0.85;
    }
    100% {
        stroke-dashoffset: -240;
        opacity: 0;
    }
}

@keyframes slowSpin {
    from {
        transform: rotate(0deg);
    }
    to {
        transform: rotate(360deg);
    }
}

@keyframes slowSpinReverse {
    from {
        transform: rotate(360deg);
    }
    to {
        transform: rotate(0deg);
    }
}

@keyframes nodeTwinkle {
    0%,
    100% {
        opacity: 0.16;
    }
    50% {
        opacity: 0.78;
    }
}

@keyframes liveDotPulse {
    0%,
    100% {
        transform: scale(1);
        box-shadow: 0 0 8px rgba(0, 229, 160, 0.85);
    }
    50% {
        transform: scale(1.18);
        box-shadow: 0 0 16px rgba(0, 229, 160, 1);
    }
}

@keyframes flightDashFlow {
    from {
        stroke-dashoffset: 22;
    }
    to {
        stroke-dashoffset: 0;
    }
}

@keyframes shuttleFloat {
    0%,
    100% {
        transform: translateY(0);
    }
    50% {
        transform: translateY(-3.2px);
    }
}

@media (prefers-reduced-motion: reduce) {
    .hero-stage {
        .ambient-glow,
        .ambient-glow-secondary,
        .hero-bg-arcs .bg-arc-stream,
        .hero-bg-arcs .court-ring,
        .hero-bg-arcs .bg-node,
        .eyebrow .live-dot,
        .trajectory-svg .flight-path,
        .trajectory-svg .shuttle-bob {
            animation: none !important;
        }
    }
}

@media (max-width: 1100px) {
    .hero-stage {
        padding: 36px 28px 48px;

        .hero-inner {
            grid-template-columns: 1fr;
            gap: 36px;
        }
    }
}

@media (max-width: 640px) {
    .hero-stage {
        padding: 28px 18px 40px;

        .loop-strip {
            grid-template-columns: 1fr;
        }
    }
}
</style>
