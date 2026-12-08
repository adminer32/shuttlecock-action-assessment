<script setup lang="ts">
import { onMounted, onUnmounted, ref } from 'vue';

interface Props {
    mouseX: number;
    mouseY: number;
    mouseActive: boolean;
}

const props = defineProps<Props>();

const canvasRef = ref<HTMLCanvasElement | null>(null);

let rafId = 0;
let resizeObserver: ResizeObserver | null = null;
let intersectionObserver: IntersectionObserver | null = null;
let reducedMotionQuery: MediaQueryList | null = null;
let isIntersecting = true;
let isPageVisible = true;
let isReducedMotion = false;

let width = 0;
let height = 0;
let dpr = 1;

// 平滑鼠标状态，避免进出时生硬跳变
let smoothMx = 0;
let smoothMy = 0;
let smoothMouseInfluence = 0;

// 网格拓扑：3D 透视场地空间坐标
const COLS = 44;
const ROWS = 24;
const X_SPAN = 16.5; // 世界坐标 X 半宽，确保远端深地平线铺满超宽屏
const Z_NEAR = 1.4;
const Z_FAR = 18.5;

interface ProjectedPoint {
    sx: number;
    sy: number;
    crest: number;
    depthFactor: number;
    mouseGlow: number;
}

const gridPoints: ProjectedPoint[][] = Array.from({ length: ROWS + 1 }, () =>
    Array.from({ length: COLS + 1 }, () => ({
        sx: 0,
        sy: 0,
        crest: 0,
        depthFactor: 0,
        mouseGlow: 0,
    })),
);

const resizeCanvas = () => {
    const canvas = canvasRef.value;
    if (!canvas) return;
    const parent = canvas.parentElement;
    if (!parent) return;

    const rect = parent.getBoundingClientRect();
    width = Math.max(1, Math.floor(rect.width));
    height = Math.max(1, Math.floor(rect.height));
    dpr = Math.min(window.devicePixelRatio || 1, 2);

    canvas.width = Math.floor(width * dpr);
    canvas.height = Math.floor(height * dpr);

    if (smoothMx === 0 && smoothMy === 0) {
        smoothMx = width * 0.55;
        smoothMy = height * 0.62;
    }

    if (isReducedMotion) {
        drawFrame(0);
    }
};

const drawFrame = (timeSec: number) => {
    const canvas = canvasRef.value;
    if (!canvas || width === 0 || height === 0) return;
    const ctx = canvas.getContext('2d');
    if (!ctx) return;

    // 鼠标平滑插值
    const targetInfluence = props.mouseActive ? 1 : 0;
    smoothMouseInfluence += (targetInfluence - smoothMouseInfluence) * 0.075;
    if (props.mouseActive) {
        smoothMx += (props.mouseX - smoothMx) * 0.12;
        smoothMy += (props.mouseY - smoothMy) * 0.12;
    }

    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    ctx.clearRect(0, 0, width, height);

    const isNarrow = width < 720;
    const horizonY = height * (isNarrow ? 0.38 : 0.31);
    const fov = Math.max(height * 0.94, width * 0.52);
    const camY = 1.24;
    const centerX = width * 0.5;
    const mouseRadius = isNarrow ? 150 : 250;
    const mouseRadiusSq = mouseRadius * mouseRadius;

    // 1. 远端地平线柔和大气微光带（不遮挡上方环境光球）
    const horizonBandY = horizonY + (camY / Z_FAR) * fov;
    const horizonGrad = ctx.createLinearGradient(0, horizonBandY - 36, 0, horizonBandY + 92);
    horizonGrad.addColorStop(0, 'rgba(11, 15, 20, 0)');
    horizonGrad.addColorStop(0.36, 'rgba(255, 77, 45, 0.075)');
    horizonGrad.addColorStop(0.52, 'rgba(0, 229, 160, 0.05)');
    horizonGrad.addColorStop(1, 'rgba(11, 15, 20, 0)');
    ctx.fillStyle = horizonGrad;
    ctx.fillRect(0, horizonBandY - 36, width, 128);

    // 2. 计算全部 3D 网格点投影坐标与波浪起伏
    for (let r = 0; r <= ROWS; r++) {
        const v = r / ROWS; // 0 = 近处底部, 1 = 远端地平线
        const z = Z_NEAR + (Z_FAR - Z_NEAR) * Math.pow(v, 1.55);
        const scale = fov / z;

        // 远端地平线附近平滑归零，中景与近景呈现优雅纵深起伏
        const depthFade = Math.pow(1 - v, 1.45) * Math.min(1, v * 4.5 + 0.35);
        const waveAmp = Math.sin(v * Math.PI) * 0.95 + 0.22;

        for (let c = 0; c <= COLS; c++) {
            const u = (c / COLS) * 2 - 1; // -1 .. 1
            const x = u * X_SPAN;

            // 双低频行波叠加，呈现动捕标定场的慢速潮汐起伏
            const w1 = Math.sin(x * 0.62 + z * 0.72 - timeSec * 0.86);
            const w2 = Math.cos(x * 0.38 - z * 0.58 + timeSec * 0.58);
            const combined = (w1 * 0.62 + w2 * 0.38) * waveAmp;
            const elevation = combined * 0.175;

            const baseSx = centerX + x * scale;
            const baseSy = horizonY + (camY - elevation) * scale;

            // 鼠标轻触涟漪（局部柔和托起 + 扩散波纹）
            let mouseLift = 0;
            let mouseGlow = 0;
            if (smoothMouseInfluence > 0.005) {
                const dx = baseSx - smoothMx;
                const dy = baseSy - smoothMy;
                const distSq = dx * dx + dy * dy;
                if (distSq < mouseRadiusSq) {
                    const dist = Math.sqrt(distSq);
                    const falloff = Math.exp(-distSq / (mouseRadiusSq * 0.36));
                    const ripple = Math.cos(dist * 0.036 - timeSec * 2.8) * 0.35 + 0.65;
                    mouseLift = falloff * ripple * 24 * smoothMouseInfluence * (0.35 + 0.65 * (1 - v));
                    mouseGlow = falloff * smoothMouseInfluence;
                }
            }

            const pt = gridPoints[r][c];
            pt.sx = baseSx;
            pt.sy = baseSy - mouseLift;
            pt.crest = (combined + 1) * 0.5;
            pt.depthFactor = depthFade;
            pt.mouseGlow = mouseGlow;
        }
    }

    // 3. 绘制横向纬线（沿深度逐行衰减透明度，呈现透视纵深）
    ctx.lineWidth = 1;
    for (let r = 0; r <= ROWS; r++) {
        const v = r / ROWS;
        const baseAlpha = Math.pow(1 - v, 1.55) * 0.21;
        if (baseAlpha < 0.006) continue;

        ctx.beginPath();
        for (let c = 0; c <= COLS; c++) {
            const pt = gridPoints[r][c];
            if (c === 0) {
                ctx.moveTo(pt.sx, pt.sy);
            } else {
                ctx.lineTo(pt.sx, pt.sy);
            }
        }
        ctx.strokeStyle = `rgba(196, 214, 236, ${baseAlpha.toFixed(3)})`;
        ctx.stroke();
    }

    // 4. 绘制纵向透视经线（汇聚向地平线消失点）
    for (let c = 0; c <= COLS; c++) {
        const u = Math.abs((c / COLS) * 2 - 1);
        const sideFade = Math.max(0.22, 1 - u * 0.68);
        const startPt = gridPoints[0][c];
        const endPt = gridPoints[ROWS][c];

        const lineGrad = ctx.createLinearGradient(startPt.sx, startPt.sy, endPt.sx, endPt.sy);
        lineGrad.addColorStop(0, `rgba(196, 214, 236, ${(0.175 * sideFade).toFixed(3)})`);
        lineGrad.addColorStop(0.5, `rgba(196, 214, 236, ${(0.11 * sideFade).toFixed(3)})`);
        lineGrad.addColorStop(1, 'rgba(196, 214, 236, 0)');

        ctx.beginPath();
        for (let r = 0; r <= ROWS; r++) {
            const pt = gridPoints[r][c];
            if (r === 0) {
                ctx.moveTo(pt.sx, pt.sy);
            } else {
                ctx.lineTo(pt.sx, pt.sy);
            }
        }
        ctx.strokeStyle = lineGrad;
        ctx.stroke();
    }

    // 5. 鼠标邻近区域局部朱红高光网格线段
    if (smoothMouseInfluence > 0.02) {
        ctx.lineWidth = 1.2;
        for (let r = 0; r < ROWS; r++) {
            for (let c = 0; c < COLS; c++) {
                const p0 = gridPoints[r][c];
                if (p0.mouseGlow < 0.08) continue;

                const pRight = gridPoints[r][c + 1];
                const pNext = gridPoints[r + 1][c];
                const gAlpha = Math.min(0.48, p0.mouseGlow * 0.48 * (0.45 + p0.depthFactor));

                ctx.strokeStyle = `rgba(255, 77, 45, ${gAlpha.toFixed(3)})`;
                ctx.beginPath();
                ctx.moveTo(p0.sx, p0.sy);
                ctx.lineTo(pRight.sx, pRight.sy);
                ctx.moveTo(p0.sx, p0.sy);
                ctx.lineTo(pNext.sx, pNext.sy);
                ctx.stroke();
            }
        }
    }

    // 6. 波峰交点微粒高亮（翡翠绿波峰 + 朱红高点/光标邻域）
    for (let r = 1; r < ROWS; r++) {
        const v = r / ROWS;
        const sizeScale = 1 - v * 0.55;

        for (let c = 1; c < COLS; c++) {
            const pt = gridPoints[r][c];
            if (pt.sx < -10 || pt.sx > width + 10 || pt.sy < horizonY - 12 || pt.sy > height + 10) {
                continue;
            }

            const crestStrength = Math.max(0, (pt.crest - 0.56) / 0.44);
            const nodeEnergy = Math.max(crestStrength * 0.88, pt.mouseGlow);
            if (nodeEnergy < 0.08) continue;

            const alpha = Math.min(0.88, nodeEnergy * (0.28 + pt.depthFactor * 0.8));
            if (alpha < 0.04) continue;

            const radius = (1.15 + nodeEnergy * 1.65) * sizeScale;
            const useVermilion = pt.mouseGlow > 0.18 || (crestStrength > 0.72 && (c + r) % 3 === 0);

            ctx.beginPath();
            ctx.arc(pt.sx, pt.sy, radius, 0, Math.PI * 2);
            ctx.fillStyle = useVermilion
                ? `rgba(255, 96, 66, ${alpha.toFixed(3)})`
                : `rgba(0, 229, 160, ${(alpha * 0.9).toFixed(3)})`;
            ctx.fill();
        }
    }
};

let startTime = 0;

const tick = (now: number) => {
    if (!startTime) startTime = now;
    const elapsedSec = (now - startTime) * 0.001;
    drawFrame(elapsedSec);
    if (shouldAnimate()) {
        rafId = requestAnimationFrame(tick);
    } else {
        rafId = 0;
    }
};

const shouldAnimate = () => !isReducedMotion && isIntersecting && isPageVisible;

const syncLoop = () => {
    if (shouldAnimate()) {
        if (!rafId) {
            rafId = requestAnimationFrame(tick);
        }
    } else {
        if (rafId) {
            cancelAnimationFrame(rafId);
            rafId = 0;
        }
        if (isReducedMotion) {
            drawFrame(0);
        }
    }
};

const onVisibilityChange = () => {
    isPageVisible = document.visibilityState === 'visible';
    syncLoop();
};

const onReducedMotionChange = (e: MediaQueryListEvent) => {
    isReducedMotion = e.matches;
    syncLoop();
};

onMounted(() => {
    reducedMotionQuery = window.matchMedia('(prefers-reduced-motion: reduce)');
    isReducedMotion = reducedMotionQuery.matches;
    reducedMotionQuery.addEventListener?.('change', onReducedMotionChange);
    document.addEventListener('visibilitychange', onVisibilityChange);

    resizeCanvas();
    if (canvasRef.value?.parentElement) {
        resizeObserver = new ResizeObserver(() => resizeCanvas());
        resizeObserver.observe(canvasRef.value.parentElement);

        intersectionObserver = new IntersectionObserver(
            (entries) => {
                isIntersecting = entries[0]?.isIntersecting ?? true;
                syncLoop();
            },
            { threshold: 0.02 },
        );
        intersectionObserver.observe(canvasRef.value.parentElement);
    }

    syncLoop();
});

onUnmounted(() => {
    if (rafId) cancelAnimationFrame(rafId);
    resizeObserver?.disconnect();
    intersectionObserver?.disconnect();
    document.removeEventListener('visibilitychange', onVisibilityChange);
    reducedMotionQuery?.removeEventListener?.('change', onReducedMotionChange);
});
</script>

<template>
    <canvas ref="canvasRef" class="kinetic-court-canvas" aria-hidden="true"></canvas>
</template>

<style scoped lang="scss">
.kinetic-court-canvas {
    position: absolute;
    inset: 0;
    width: 100%;
    height: 100%;
    display: block;
    z-index: 0;
    pointer-events: none;
}
</style>
