<template>
  <div class="container">
    <h1>Upload Image for Prediction</h1>
    















    <input type="file" @change="handleFileUpload" />
    <button @click="submitImage" :disabled="!selectedFile">Upload</button>

    <div v-if="loading">Processing...</div>

    <div v-if="response">
      <h2>Predictions:</h2>
      <ul>
        <li v-for="(prediction, index) in response.predictions" :key="index">
          {{ prediction.class }} - Confidence: {{ (prediction.confidence * 100).toFixed(2) }}%
        </li>
      </ul>
      <img v-if="response.output_image" :src="response.output_image" alt="Processed Image" />
    </div>
  </div>
</template>

<script>
import axios from "axios";

export default {
  data() {
    return {
      selectedFile: null,
      response: null,
      loading: false,
    };
  },
  methods: {
    handleFileUpload(event) {
      this.selectedFile = event.target.files[0];
    },
    async submitImage() {
      if (!this.selectedFile) return;

      this.loading = true;
      let formData = new FormData();
      formData.append("file", this.selectedFile);

      try {
        let res = await axios.post("http://127.0.0.1:8000/api/predict/", formData, {
          headers: { "Content-Type": "multipart/form-data" },
        });

        this.response = res.data;
      } catch (error) {
        console.error("Error uploading file:", error);
      } finally {
        this.loading = false;
      }
    },
  },
};
</script>

<style scoped>
.container {
  text-align: center;
  margin-top: 20px;
}
button {
  margin-top: 10px;
  padding: 10px 20px;
  background-color: #007bff;
  color: white;
  border: none;
  cursor: pointer;
}
button:disabled {
  background-color: gray;
}
img {
  margin-top: 20px;
  max-width: 80%;
  border: 2px solid #007bff;
}
</style>
