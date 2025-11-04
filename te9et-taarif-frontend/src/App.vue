<script setup>
import { ref } from 'vue'
import axios from 'axios'

const file = ref(null)
const prediction = ref(null)
const error = ref(null)
const loading = ref(false)

const handleFileChange = (event) => {
  file.value = event.target.files[0]
}

const predictImage = async () => {
  if (!file.value) {
    error.value = 'Please select an image file'
    return
  }

  loading.value = true
  error.value = null

  const formData = new FormData()
  formData.append('file', file.value)

  try {
    const response = await axios.post('https://localhost:7000/api/prediction', formData, {
      headers: {
        'Content-Type': 'multipart/form-data'
      }
    })
    prediction.value = response.data
  } catch (err) {
    error.value = err.response?.data?.error || 'An error occurred while processing the image'
  } finally {
    loading.value = false
  }
}
</script>

<template>
  <div class="container">
    <h1>Image Prediction</h1>
    
    <div class="upload-section">
      <input type="file" @change="handleFileChange" accept="image/*" />
      <button @click="predictImage" :disabled="loading">
        {{ loading ? 'Processing...' : 'Predict' }}
      </button>
    </div>

    <div v-if="error" class="error">
      {{ error }}
    </div>

    <div v-if="prediction" class="results">
      <h2>Results</h2>
      <div class="image-container">
        <img :src="prediction.output_image" alt="Output Image" />
      </div>
      
      <div class="predictions">
        <h3>Predictions</h3>
        <ul>
          <li v-for="(pred, index) in prediction.predictions" :key="index">
            {{ pred.class }} ({{ (pred.confidence * 100).toFixed(2) }}%)
          </li>
        </ul>
      </div>

      <div class="cropped-images">
        <h3>Cropped Images</h3>
        <div class="image-grid">
          <img v-for="(image, index) in prediction.cropped_images" 
               :key="index" 
               :src="image" 
               :alt="`Cropped ${index + 1}`" />
        </div>
      </div>
    </div>
  </div>
</template>

<style>
.container {
  max-width: 1200px;
  margin: 0 auto;
  padding: 2rem;
}

.upload-section {
  margin: 2rem 0;
  display: flex;
  gap: 1rem;
  align-items: center;
}

.error {
  color: red;
  margin: 1rem 0;
}

.results {
  margin-top: 2rem;
}

.image-container {
  margin: 1rem 0;
}

.image-container img {
  max-width: 100%;
  height: auto;
}

.predictions {
  margin: 1rem 0;
}

.image-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
  gap: 1rem;
  margin-top: 1rem;
}

.image-grid img {
  width: 100%;
  height: auto;
  object-fit: cover;
}
</style> 