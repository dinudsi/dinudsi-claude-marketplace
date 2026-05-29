FROM node:latest
WORKDIR /app
COPY package*.json ./
RUN apt-get update && apt-get install -y python
COPY .env ./
ENV API_KEY = "mysecret123"
COPY . .
CMD ["node", "app.js"]
