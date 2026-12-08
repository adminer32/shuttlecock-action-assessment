<script setup lang="ts">
defineProps<{
    loading?: boolean;
    type?: 'submit';
}>();
</script>

<template>
    <button class="button" :type="type">
        <img class="loading" src="./loading.gif" alt="" v-if="loading" />
        <slot />
    </button>
</template>

<style scoped lang="scss">
.button {
    all: unset;
    padding: 8px 18px;
    background-color: #ff4d2d;
    box-shadow: 0 6px 16px rgba(255, 77, 45, 0.24);
    color: #fff;
    border-radius: 8px;
    display: flex;
    align-items: center;
    justify-content: center;
    transition: background-color 0.2s ease, transform 0.2s ease, box-shadow 0.2s ease;
    font-size: 14px;
    font-weight: 600;
    cursor: pointer;
    user-select: none;
    overflow: hidden;
    white-space: nowrap;

    .loading {
        width: 20px;
        margin-right: 5px;
    }

    &:hover {
        background-color: #ff6042;
        transform: translateY(-1px);
        box-shadow: 0 8px 20px rgba(255, 77, 45, 0.34);
    }
}
</style>
