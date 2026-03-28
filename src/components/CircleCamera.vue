<template>
  <!-- 只有这个最外层 wrapper 允许拖拽 -->
  <div
    class="w-screen h-screen flex items-center justify-center bg-transparent"
    style="-webkit-app-region: drag">
    <div class="relative w-[380px] h-[380px] rounded-full overflow-hidden shadow-xl">
      <!-- 视频 -->
      <video
        ref="videoRef"
        autoplay
        playsinline
        muted
        class="w-full h-full object-cover scale-x-[-1]"
        :style="{ filter: `brightness(${brightness}) contrast(${contrast})` }"
        style="-webkit-app-region: drag" />

      <!-- 加载 -->
      <div
        v-if="!isStarted"
        class="absolute inset-0 flex flex-col items-center justify-center bg-black/80 text-white"
        style="-webkit-app-region: no-drag">
        <svg
          class="animate-spin h-8 w-8 text-white mb-2"
          xmlns="http://www.w3.org/2000/svg"
          fill="none"
          viewBox="0 0 24 24">
          <circle
            class="opacity-25"
            cx="12"
            cy="12"
            r="10"
            stroke="currentColor"
            stroke-width="4"></circle>
          <path
            class="opacity-75"
            fill="currentColor"
            d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
        </svg>
        <span>摄像头启动中...</span>
      </div>

      <!-- 关闭按钮 -->
      <el-button
        @click="closeApp"
        class="absolute top-4 right-4 w-8 h-8 rounded-full bg-black/50 text-white flex items-center justify-center hover:bg-red-500 transition text-white"
        style="-webkit-app-region: no-drag"
        type="primary">
        关闭摄像头
      </el-button>

      <!-- 控制面板（禁止拖拽，否则滑块不能用） -->
      <div
        class="absolute bottom-3 left-1/2 -translate-x-1/2 w-65 bg-black/60 p-3 rounded-xl flex flex-col gap-2"
        style="-webkit-app-region: no-drag">
        <div class="flex items-center gap-2 text-white text-sm">
          <span class="w-12">亮度</span>
          <el-slider
            v-model="brightness"
            :min="0"
            :max="3"
            :step="0.1"
            class="flex-1" />
        </div>
        <div class="flex items-center gap-2 text-white text-sm">
          <span class="w-12">对比度</span>
          <el-slider
            v-model="contrast"
            :min="0"
            :max="3"
            :step="0.1"
            class="flex-1" />
        </div>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
// import { ElMessage, ElSlider } from 'element-plus'
// import { onMounted, onUnmounted, ref } from 'vue'

const videoRef = ref<HTMLVideoElement | null>(null)
const isStarted = ref(false)
let mediaStream: MediaStream | null = null

const brightness = ref(1.4)
const contrast = ref(1.1)

async function startCamera() {
  try {
    mediaStream = await navigator.mediaDevices.getUserMedia({
      video: { width: { ideal: 1280 }, height: { ideal: 720 }, facingMode: 'user' },
      audio: false,
    })
    if (videoRef.value) {
      videoRef.value.srcObject = mediaStream
      isStarted.value = true
      ElMessage.success('摄像头已启动')
    }
  } catch (err: any) {
    ElMessage.error('无法打开摄像头：' + err.message)
  }
}

function stopCamera() {
  if (mediaStream) {
    mediaStream.getTracks().forEach((track) => track.stop())
    mediaStream = null
  }
}

function closeApp() {
  stopCamera()
  window.close()
}

onMounted(() => startCamera())
onUnmounted(() => stopCamera())
</script>
