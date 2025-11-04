<template>
  <div class="container max-w-7xl mx-auto px-4 py-8">
    <h1
      class="text-3xl font-bold mb-8 text-center bg-gradient-to-r from-blue-600 to-purple-600 bg-clip-text text-transparent"
    >
      ID Card Scanner
    </h1>

    <!-- File Upload Area -->
    <div
      class="upload-zone cursor-pointer p-12 flex justify-center bg-white border-2 border-dashed border-gray-300 rounded-2xl dark:bg-[#1e2021] dark:border-neutral-600 hover:border-blue-500 dark:hover:border-blue-500 transition-all duration-300"
      :class="{ 'border-blue-500 dark:border-blue-500': dragOver }"
      @click="triggerFileInput"
      @dragover.prevent="dragOver = true"
      @dragleave="dragOver = false"
      @drop="handleDrop"
    >
      <div class="text-center">
        <span
          class="inline-flex justify-center items-center size-20 text-white rounded-full bg-gradient-to-br from-blue-500 to-purple-600 shadow-lg"
        >
          <svg
            class="shrink-0 size-10"
            xmlns="http://www.w3.org/2000/svg"
            width="24"
            height="24"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            stroke-width="2"
            stroke-linecap="round"
            stroke-linejoin="round"
          >
            <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"></path>
            <polyline points="17 8 12 3 7 8"></polyline>
            <line x1="12" x2="12" y1="3" y2="15"></line>
          </svg>
        </span>

        <div class="mt-6 flex flex-wrap justify-center text-base text-gray-600">
          <span class="pe-1 font-medium text-gray-800 dark:text-neutral-200">
            Drop your ID card here or
          </span>
          <span
            class="font-semibold text-blue-600 hover:text-blue-700 rounded-lg decoration-2 hover:underline dark:text-blue-500 dark:hover:text-blue-600"
          >
            browse
          </span>
        </div>

        <p class="mt-2 text-sm text-gray-500 dark:text-neutral-400">
          Supports JPG, PNG up to 2MB
        </p>
      </div>
    </div>

    <input
      type="file"
      ref="fileInput"
      class="hidden"
      accept="image/*"
      @change="handleFileUpload"
    />

    <!-- Loading State -->
    <div v-if="loading" class="mt-8 flex flex-col items-center">
      <div
        class="animate-spin rounded-full h-16 w-16 border-b-4 border-blue-600"
      ></div>
      <p class="mt-4 text-gray-600 dark:text-gray-400">Processing ID card...</p>
    </div>

    <!-- Results Section -->
    <div v-if="response && !loading" class="mt-12">
      <!-- Action Buttons -->
      <div class="flex justify-center gap-4 mb-8">
        <button
          @click="clearFile"
          class="px-6 py-3 bg-gradient-to-r from-red-500 to-red-600 text-white rounded-lg shadow-lg hover:shadow-xl transform hover:scale-105 transition-all duration-200 flex items-center gap-2"
        >
          <svg
            xmlns="http://www.w3.org/2000/svg"
            class="h-5 w-5"
            viewBox="0 0 20 20"
            fill="currentColor"
          >
            <path
              fill-rule="evenodd"
              d="M9 2a1 1 0 00-.894.553L7.382 4H4a1 1 0 000 2v10a2 2 0 002 2h8a2 2 0 002-2V6a1 1 0 100-2h-3.382l-.724-1.447A1 1 0 0011 2H9zM7 8a1 1 0 012 0v6a1 1 0 11-2 0V8zm5-1a1 1 0 00-1 1v6a1 1 0 102 0V8a1 1 0 00-1-1z"
              clip-rule="evenodd"
            />
          </svg>
          Clear & Upload New
        </button>
      </div>

      <div class="space-y-8">
        <!-- Top Row: Processed Image and Detection Summary -->
        <div class="grid grid-cols-1 lg:grid-cols-2 gap-8">
          <!-- Left Column: Processed Image -->
          <div class="bg-white dark:bg-[#1e2021] rounded-2xl shadow-xl p-6">
            <h2
              class="text-xl font-bold mb-4 text-gray-800 dark:text-white flex items-center gap-2"
            >
              <svg
                xmlns="http://www.w3.org/2000/svg"
                class="h-6 w-6 text-blue-600"
                fill="none"
                viewBox="0 0 24 24"
                stroke="currentColor"
              >
                <path
                  stroke-linecap="round"
                  stroke-linejoin="round"
                  stroke-width="2"
                  d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z"
                />
              </svg>
              Detected ID Card
            </h2>
            <img
              v-if="response.output_image"
              :src="response.output_image"
              class="w-full rounded-lg border-2 border-gray-200 dark:border-gray-700 shadow-md hover:shadow-2xl transition-shadow duration-300"
              alt="Processed ID Card"
            />
            <p
              class="mt-3 text-sm text-gray-500 dark:text-gray-400 text-center"
            >
              {{ fileName }}
            </p>
          </div>

          <!-- Right Column: Detection Summary -->
          <div
            class="bg-gradient-to-br from-blue-50 to-purple-50 dark:from-gray-800 dark:to-gray-900 rounded-2xl shadow-xl p-6 border border-blue-100 dark:border-gray-700"
          >
            <h2
              class="text-xl font-bold mb-4 text-gray-800 dark:text-white flex items-center gap-2"
            >
              <svg
                xmlns="http://www.w3.org/2000/svg"
                class="h-6 w-6 text-blue-600"
                fill="none"
                viewBox="0 0 24 24"
                stroke="currentColor"
              >
                <path
                  stroke-linecap="round"
                  stroke-linejoin="round"
                  stroke-width="2"
                  d="M9 5H7a2 2 0 00-2 2v12a2 2 0 002 2h10a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2m-6 9l2 2 4-4"
                />
              </svg>
              Detection Summary
            </h2>

            <div class="space-y-3">
              <div
                class="flex items-center justify-between p-3 bg-white dark:bg-gray-800 rounded-lg"
              >
                <span
                  class="text-sm font-medium text-gray-600 dark:text-gray-400"
                  >Total Fields Detected</span
                >
                <span class="text-2xl font-bold text-blue-600">{{
                  response.predictions.length
                }}</span>
              </div>

              <div
                class="flex items-center justify-between p-3 bg-white dark:bg-gray-800 rounded-lg"
              >
                <span
                  class="text-sm font-medium text-gray-600 dark:text-gray-400"
                  >Average Confidence</span
                >
                <span class="text-2xl font-bold text-green-600"
                  >{{ averageConfidence }}%</span
                >
              </div>
            </div>
          </div>
        </div>

        <!-- Full Width: Detected Fields Card -->
        <div class="bg-white dark:bg-[#1e2021] rounded-2xl shadow-xl p-6">
          <h2
            class="text-xl font-bold mb-4 text-gray-800 dark:text-white flex items-center gap-2"
          >
            <svg
              xmlns="http://www.w3.org/2000/svg"
              class="h-6 w-6 text-purple-600"
              fill="none"
              viewBox="0 0 24 24"
              stroke="currentColor"
            >
              <path
                stroke-linecap="round"
                stroke-linejoin="round"
                stroke-width="2"
                d="M7 21a4 4 0 01-4-4V5a2 2 0 012-2h4a2 2 0 012 2v12a4 4 0 01-4 4zm0 0h12a2 2 0 002-2v-4a2 2 0 00-2-2h-2.343M11 7.343l1.657-1.657a2 2 0 012.828 0l2.829 2.829a2 2 0 010 2.828l-8.486 8.485M7 17h.01"
              />
            </svg>
            Detected Fields
          </h2>

          <div
            class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 gap-3 max-h-96 overflow-y-auto custom-scrollbar"
          >
            <div
              v-for="(prediction, index) in response.predictions"
              :key="index"
              class="p-4 bg-gradient-to-r from-gray-50 to-blue-50 dark:from-gray-800 dark:to-gray-900 rounded-lg border-l-4 border-blue-500 hover:shadow-md transition-shadow duration-200"
            >
              <div class="flex items-center justify-between mb-2">
                <span
                  class="font-semibold text-gray-800 dark:text-white capitalize text-sm"
                >
                  {{ formatFieldName(prediction.class) }}
                </span>
                <span
                  class="px-2 py-1 rounded-full text-xs font-bold"
                  :class="getConfidenceClass(prediction.confidence)"
                >
                  {{ (prediction.confidence * 100).toFixed(1) }}%
                </span>
              </div>

              <!-- Confidence Bar -->
              <div class="w-full bg-gray-200 dark:bg-gray-700 rounded-full h-2">
                <div
                  class="h-2 rounded-full transition-all duration-500"
                  :class="getConfidenceBarClass(prediction.confidence)"
                  :style="{ width: prediction.confidence * 100 + '%' }"
                ></div>
              </div>
            </div>
          </div>
        </div>
      </div>

      <!-- Extracted Sections (Cropped Images) -->
      <div
        v-if="response.cropped_images && response.cropped_images.length"
        class="mt-8"
      >
        <div class="bg-white dark:bg-[#1e2021] rounded-2xl shadow-xl p-6">
          <h2
            class="text-xl font-bold mb-6 text-gray-800 dark:text-white flex items-center gap-2"
          >
            <svg
              xmlns="http://www.w3.org/2000/svg"
              class="h-6 w-6 text-indigo-600"
              fill="none"
              viewBox="0 0 24 24"
              stroke="currentColor"
            >
              <path
                stroke-linecap="round"
                stroke-linejoin="round"
                stroke-width="2"
                d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z"
              />
            </svg>
            Extracted Field Images
            <span
              class="text-sm font-normal text-gray-500 dark:text-gray-400 ml-2"
              >(Click to view full size)</span
            >
          </h2>

          <div class="grid grid-cols-2 md:grid-cols-3 lg:grid-cols-4 gap-4">
            <div
              v-for="(image, index) in response.cropped_images"
              :key="index"
              @click="openImageModal(image, index)"
              class="group relative aspect-square bg-gray-100 dark:bg-gray-800 rounded-lg overflow-hidden shadow-md hover:shadow-xl transition-all duration-300 transform hover:scale-105 cursor-pointer"
            >
              <img
                :src="image"
                class="w-full h-full object-cover"
                :alt="`Field ${index + 1}`"
              />
              <div
                class="absolute inset-0 bg-black bg-opacity-0 group-hover:bg-opacity-50 transition-all duration-300 flex flex-col items-center justify-center"
              >
                <svg
                  xmlns="http://www.w3.org/2000/svg"
                  class="h-10 w-10 text-white opacity-0 group-hover:opacity-100 transition-opacity duration-300 mb-2"
                  fill="none"
                  viewBox="0 0 24 24"
                  stroke="currentColor"
                >
                  <path
                    stroke-linecap="round"
                    stroke-linejoin="round"
                    stroke-width="2"
                    d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0zM10 7v3m0 0v3m0-3h3m-3 0H7"
                  />
                </svg>
                <span
                  class="text-white font-bold opacity-0 group-hover:opacity-100 transition-opacity duration-300 text-center px-2"
                >
                  {{ formatFieldName(response.predictions[index]?.class) }}
                </span>
              </div>
              <div
                class="absolute top-2 right-2 bg-white dark:bg-gray-800 px-2 py-1 rounded-full text-xs font-bold opacity-0 group-hover:opacity-100 transition-opacity duration-300"
              >
                {{ index + 1 }}
              </div>
            </div>
          </div>
        </div>
      </div>

      <!-- Image Modal -->
      <div
        v-if="modalImage"
        @click="closeImageModal"
        class="fixed inset-0 z-50 flex items-center justify-center bg-black bg-opacity-90 p-4 backdrop-blur-sm"
      >
        <div class="relative max-w-5xl max-h-full" @click.stop>
          <!-- Close button -->
          <button
            @click="closeImageModal"
            class="absolute -top-12 right-0 text-white hover:text-gray-300 transition-colors duration-200 flex items-center gap-2 bg-red-600 px-4 py-2 rounded-lg"
          >
            <svg
              xmlns="http://www.w3.org/2000/svg"
              class="h-6 w-6"
              fill="none"
              viewBox="0 0 24 24"
              stroke="currentColor"
            >
              <path
                stroke-linecap="round"
                stroke-linejoin="round"
                stroke-width="2"
                d="M6 18L18 6M6 6l12 12"
              />
            </svg>
            Close
          </button>

          <!-- Image info -->
          <div
            class="absolute -top-12 left-0 text-white bg-blue-600 px-4 py-2 rounded-lg"
          >
            <span class="font-bold">{{
              formatFieldName(response.predictions[modalImageIndex]?.class)
            }}</span>
            <span class="ml-3 opacity-75"
              >Confidence:
              {{
                (
                  response.predictions[modalImageIndex]?.confidence * 100
                ).toFixed(1)
              }}%</span
            >
          </div>

          <!-- Image -->
          <img
            :src="modalImage"
            class="max-w-full max-h-[80vh] rounded-lg shadow-2xl border-4 border-white"
            alt="Full size field image"
          />

          <!-- Download button -->
          <a
            :href="modalImage"
            :download="`field_${modalImageIndex + 1}.jpg`"
            class="absolute -bottom-12 left-0 text-white hover:text-gray-300 transition-colors duration-200 flex items-center gap-2 bg-green-600 px-4 py-2 rounded-lg"
            @click.stop
          >
            <svg
              xmlns="http://www.w3.org/2000/svg"
              class="h-5 w-5"
              viewBox="0 0 20 20"
              fill="currentColor"
            >
              <path
                fill-rule="evenodd"
                d="M3 17a1 1 0 011-1h12a1 1 0 110 2H4a1 1 0 01-1-1zm3.293-7.707a1 1 0 011.414 0L9 10.586V3a1 1 0 112 0v7.586l1.293-1.293a1 1 0 111.414 1.414l-3 3a1 1 0 01-1.414 0l-3-3a1 1 0 010-1.414z"
                clip-rule="evenodd"
              />
            </svg>
            Download
          </a>

          <!-- Navigation arrows if multiple images -->
          <button
            v-if="modalImageIndex > 0"
            @click.stop="previousImage"
            class="absolute left-4 top-1/2 transform -translate-y-1/2 bg-blue-600 hover:bg-blue-700 text-white rounded-full p-3 transition-all duration-200"
          >
            <svg
              xmlns="http://www.w3.org/2000/svg"
              class="h-6 w-6"
              fill="none"
              viewBox="0 0 24 24"
              stroke="currentColor"
            >
              <path
                stroke-linecap="round"
                stroke-linejoin="round"
                stroke-width="2"
                d="M15 19l-7-7 7-7"
              />
            </svg>
          </button>

          <button
            v-if="modalImageIndex < response.cropped_images.length - 1"
            @click.stop="nextImage"
            class="absolute right-4 top-1/2 transform -translate-y-1/2 bg-blue-600 hover:bg-blue-700 text-white rounded-full p-3 transition-all duration-200"
          >
            <svg
              xmlns="http://www.w3.org/2000/svg"
              class="h-6 w-6"
              fill="none"
              viewBox="0 0 24 24"
              stroke="currentColor"
            >
              <path
                stroke-linecap="round"
                stroke-linejoin="round"
                stroke-width="2"
                d="M9 5l7 7-7 7"
              />
            </svg>
          </button>
        </div>
      </div>
    </div>
  </div>
</template>

<script>
import axios from "axios";

export default {
  data() {
    return {
      selectedFile: null,
      preview: null,
      fileName: "",
      response: null,
      loading: false,
      dragOver: false,
      modalImage: null,
      modalImageIndex: null,
    };
  },
  mounted() {
    // Add keyboard event listener for modal navigation
    window.addEventListener("keydown", this.handleKeydown);
  },
  beforeUnmount() {
    // Clean up event listener
    window.removeEventListener("keydown", this.handleKeydown);
  },
  computed: {
    isImage() {
      return this.selectedFile && this.selectedFile.type.startsWith("image/");
    },
    averageConfidence() {
      if (!this.response || !this.response.predictions.length) return 0;
      const sum = this.response.predictions.reduce(
        (acc, pred) => acc + pred.confidence,
        0
      );
      return ((sum / this.response.predictions.length) * 100).toFixed(1);
    },
  },
  methods: {
    triggerFileInput() {
      this.$refs.fileInput.click();
    },
    handleFileUpload(event) {
      const file = event.target.files[0];
      this.processFile(file);
    },
    handleDrop(event) {
      event.preventDefault();
      this.dragOver = false;
      const file = event.dataTransfer.files[0];
      this.processFile(file);
    },
    processFile(file) {
      if (!file) return;

      if (file.size > 2 * 1024 * 1024) {
        alert("File size exceeds 2MB limit.");
        return;
      }

      this.selectedFile = file;
      this.fileName = file.name;

      // Generate preview for images
      if (this.isImage) {
        const reader = new FileReader();
        reader.onload = (e) => {
          this.preview = e.target.result;
        };
        reader.readAsDataURL(file);
      }

      // Auto upload when file is selected
      this.uploadFile(file);
    },
    clearFile() {
      this.selectedFile = null;
      this.preview = null;
      this.fileName = "";
      this.response = null;
      this.$refs.fileInput.value = "";
    },
    async uploadFile(file) {
      this.loading = true;
      let formData = new FormData();
      formData.append("file", file);

      try {
        let res = await axios.post(
          "http://127.0.0.1:8000/api/predict/",
          formData,
          {
            headers: { "Content-Type": "multipart/form-data" },
          }
        );

        this.response = res.data;
      } catch (error) {
        console.error("Error uploading file:", error);
        alert("Error processing ID card. Please try again.");
      } finally {
        this.loading = false;
      }
    },
    formatFieldName(name) {
      // Convert field names to readable format
      return name.replace(/_/g, " ").replace(/\b\w/g, (l) => l.toUpperCase());
    },
    getConfidenceClass(confidence) {
      const percent = confidence * 100;
      if (percent >= 90)
        return "bg-green-100 text-green-800 dark:bg-green-900 dark:text-green-200";
      if (percent >= 70)
        return "bg-yellow-100 text-yellow-800 dark:bg-yellow-900 dark:text-yellow-200";
      return "bg-red-100 text-red-800 dark:bg-red-900 dark:text-red-200";
    },
    getConfidenceBarClass(confidence) {
      const percent = confidence * 100;
      if (percent >= 90) return "bg-gradient-to-r from-green-400 to-green-600";
      if (percent >= 70)
        return "bg-gradient-to-r from-yellow-400 to-yellow-600";
      return "bg-gradient-to-r from-red-400 to-red-600";
    },
    openImageModal(image, index) {
      this.modalImage = image;
      this.modalImageIndex = index;
      // Prevent body scroll when modal is open
      document.body.style.overflow = "hidden";
    },
    closeImageModal() {
      this.modalImage = null;
      this.modalImageIndex = null;
      // Restore body scroll
      document.body.style.overflow = "auto";
    },
    previousImage() {
      if (this.modalImageIndex > 0) {
        this.modalImageIndex--;
        this.modalImage = this.response.cropped_images[this.modalImageIndex];
      }
    },
    nextImage() {
      if (this.modalImageIndex < this.response.cropped_images.length - 1) {
        this.modalImageIndex++;
        this.modalImage = this.response.cropped_images[this.modalImageIndex];
      }
    },
    handleKeydown(event) {
      if (!this.modalImage) return;

      if (event.key === "Escape") {
        this.closeImageModal();
      } else if (event.key === "ArrowLeft") {
        this.previousImage();
      } else if (event.key === "ArrowRight") {
        this.nextImage();
      }
    },
  },
};
</script>

<style scoped>
.container {
  min-height: 100vh;
}

.upload-zone {
  transition: all 0.3s ease;
}

.upload-zone:hover {
  transform: translateY(-2px);
}

/* Custom Scrollbar */
.custom-scrollbar::-webkit-scrollbar {
  width: 8px;
}

.custom-scrollbar::-webkit-scrollbar-track {
  background: rgba(0, 0, 0, 0.1);
  border-radius: 10px;
}

.custom-scrollbar::-webkit-scrollbar-thumb {
  background: linear-gradient(180deg, #3b82f6, #8b5cf6);
  border-radius: 10px;
}

.custom-scrollbar::-webkit-scrollbar-thumb:hover {
  background: linear-gradient(180deg, #2563eb, #7c3aed);
}

/* Smooth animations */
@keyframes slideIn {
  from {
    opacity: 0;
    transform: translateY(20px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

.container > div {
  animation: slideIn 0.5s ease-out;
}
</style>
