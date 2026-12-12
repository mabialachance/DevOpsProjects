# Stage 1: Build the frontend application
# Use Node.js 24 with Alpine Linux as the base image
FROM node:24-alpine AS ui-build

# Set the working directory inside the container
WORKDIR /usr/src/app

# Copy the frontend application source code into the container
COPY my-app/ ./my-app/

# Install frontend dependencies and generate the production build
RUN cd my-app && npm install && npm run build


# Stage 2: Set up the backend server
# Use a separate Node.js 24 Alpine image for the backend
FROM node:24-alpine AS server-build

# Set the working directory for the backend application
WORKDIR /root/

# Copy the compiled frontend build from the first stage
COPY --from=ui-build /usr/src/app/my-app/build ./my-app/build

# Copy the backend package.json and package-lock.json files
COPY api/package*.json ./api/

# Install backend dependencies
RUN cd api && npm install

# Copy the backend server source code into the container
COPY api/server.js ./api/


# Document the port on which the application listens
EXPOSE 3080

# Start the backend Node.js server when the container launches
CMD ["node", "./api/server.js"]
