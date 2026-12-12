# My End-to-End DevOps Project: Jenkins, Docker, Docker Hub & AWS EC2 Server

## 1. Project Overview

In this project, I built and deployed a containerized Node.js web application using Jenkins, Docker, Docker Hub, and AWS EC2.

My objective was to establish a CI/CD workflow that automates building and publishing Docker images, then deploy the published application image to an AWS EC2 instance.

I worked through the entire process, from configuring my cloud infrastructure and installing Docker to integrating Jenkins with GitHub and deploying my application.

## 2. Technologies and Tools

- **AWS EC2:** Cloud infrastructure for hosting my application.
- **Jenkins:** Automation server for building and publishing Docker images.
- **Docker:** Containerization platform.
- **Docker Hub:** Private repository for storing Docker images.
- **GitHub:** Source code management.
- **Linux:** Operating system used to manage my EC2 instance.
- **Node.js:** Runtime environment for my application.

## 3. Project Architecture

```text
                 GitHub
                   |
                   |
                   v
                 Jenkins
                   |
             Checkout Source
                   |
                   v
              Build Docker
                 Image
                   |
                   v
               Docker Hub
             Private Repository
                   |
                   |
              Pull Image
                   |
                   v
               AWS EC2
                   |
                 Docker
                   |
                   v
             Application
               Container
                   |
               Port 3000
                   |
                   v
                Internet
```

---

# Part 1: Jenkins CI Pipeline

## 4. Configure Jenkins

I used Jenkins to automate the Docker image build and publishing process.

### Step 1: Access Jenkins

- Opened my Jenkins dashboard.
- Verified that Jenkins was running.
- Confirmed that Docker was accessible from the Jenkins container.

To verify Docker access from my Jenkins container, I used:

```bash
docker exec -it jenkins docker --version
```

I also verified communication with the Docker daemon:

```bash
docker exec -it jenkins docker version
```

Both the Docker client and server should be accessible.

### Step 2: Configure Docker Hub Credentials

I configured Docker Hub authentication in Jenkins so the pipeline could publish images to my private repository.

From the Jenkins dashboard:

1. Opened **Manage Jenkins**.
2. Selected **Credentials**.
3. Opened **System**.
4. Selected **Global credentials (unrestricted)**.
5. Clicked **Add Credentials**.

I configured the following:

| Setting | Value |
|---|---|
| Kind | Username with password |
| Scope | Global |
| Username | mabialachance |
| Password | Docker Hub access token |
| ID | docker-hub-repos |
| Description | Docker Hub Push |

I used a Docker Hub access token instead of my account password.

### Step 3: Create a Jenkins Pipeline Job

From the Jenkins dashboard:

1. Clicked **New Item**.
2. Entered the job name `react-nodejs-example`.
3. Selected **Pipeline**.
4. Clicked **OK**.

### Step 4: Connect Jenkins to GitHub

I configured Jenkins to retrieve my project directly from GitHub.

Under the job configuration:

1. Located the **Pipeline** section.
2. Selected **Pipeline script from SCM**.
3. Selected **Git** as the source control management system.
4. Entered my GitHub repository URL.
5. Selected the appropriate GitHub credentials if required.
6. Set the branch specifier to `*/main`.
7. Set the script path to `Jenkinsfile`.
8. Saved the configuration.

This allowed Jenkins to retrieve the project and execute the pipeline from my GitHub repository.

### Step 5: Execute the Jenkins Pipeline

I opened my Jenkins job and selected **Build Now**.

I monitored the execution through **Build History → Build Number → Console Output**.

The pipeline performed the following operations:

1. Checked out the source code from GitHub.
2. Authenticated with Docker Hub using Jenkins credentials.
3. Built the Docker image using the project's Dockerfile.
4. Created an image tag using the Jenkins build number.
5. Created an additional `latest` image tag.
6. Pushed both tags to my private Docker Hub repository.
7. Logged out of Docker Hub.

### Step 6: Verify the Docker Hub Images

After a successful Jenkins build, I opened my Docker Hub repository and verified that the images were published.

**My Docker Hub repository:**

https://hub.docker.com/r/mabialachance/my-demo-app/tags

For example, Jenkins build number 1 produces:

```text
mabialachance/my-demo-app:1
mabialachance/my-demo-app:latest
```

The build-number tag allows me to identify a specific build, while `latest` identifies the most recently published image.

---

# Part 2: AWS EC2 Infrastructure

## 5. Create an AWS EC2 Instance

I created an EC2 instance to host my Docker application.

### Step 1: Launch an EC2 Instance

From the AWS Management Console:

1. Opened the EC2 service.
2. Selected **Launch Instance**.
3. Entered an instance name.
4. Selected a Linux AMI.
5. Selected an instance type.
6. Created or selected an SSH key pair.
7. Configured the network settings.
8. Launched the instance.

### Step 2: Configure the Security Group

I configured the EC2 security group to allow the traffic required to manage and access my application.

The inbound rules included:

| Type | Protocol | Port | Purpose |
|---|---|---:|---|
| SSH | TCP | 22 | Remote server administration |
| Custom TCP | TCP | 3000 | External application access |

For SSH, I restricted the source to my public IP address.

For the application demonstration, I allowed public access on port 3000.

### Step 3: Connect to the EC2 Instance

After the instance started, I connected using SSH.

For Ubuntu:

```bash
ssh -i "your-key.pem" ubuntu@YOUR_EC2_PUBLIC_IP
```

For Amazon Linux:

```bash
ssh -i "your-key.pem" ec2-user@YOUR_EC2_PUBLIC_IP
```

I verified that I could access the Linux server before proceeding.

---

## 6. Install Docker on AWS EC2

I installed Docker directly on my EC2 instance.

### Ubuntu Installation

Update the package index:

```bash
sudo apt update
```

Install Docker:

```bash
sudo apt install -y docker.io
```

Start Docker:

```bash
sudo systemctl start docker
```

Enable Docker to start automatically:

```bash
sudo systemctl enable docker
```

Verify the installation:

```bash
docker --version
```

### Amazon Linux 2023 Installation

If using Amazon Linux 2023, I would use:

```bash
sudo dnf update -y
sudo dnf install -y docker
sudo systemctl start docker
sudo systemctl enable docker
docker --version
```

---

# Part 3: Deploy the Application from Docker Hub

## 7. Authenticate with Docker Hub

Because my Docker Hub repository is private, I needed to authenticate before pulling the application image.

I executed:

```bash
docker login
```

I entered my Docker Hub username and access token when prompted.

For automated authentication, I could also use:

```bash
echo "YOUR_DOCKERHUB_TOKEN" | docker login \
  --username mabialachance \
  --password-stdin
```

I avoided storing my Docker Hub access token in the project source code.

## 8. Pull the Application Image

After authentication, I downloaded the application image from my private Docker Hub repository.

```bash
docker pull mabialachance/my-demo-app:latest
```

I verified that the image was downloaded:

```bash
docker images
```

This allowed me to retrieve the application image published by my Jenkins pipeline.

## 9. Start the Docker Container

I created and started a container using the downloaded image.

```bash
docker run -d \
  --name my-demo-app \
  --restart unless-stopped \
  -p 3000:3080 \
  mabialachance/my-demo-app:latest
```

The Docker configuration performs the following:

- `-d`: Runs the container in the background.
- `--name my-demo-app`: Assigns a name to the container.
- `--restart unless-stopped`: Automatically restarts the container unless manually stopped.
- `-p 3000:3080`: Maps EC2 port 3000 to container port 3080.
- `mabialachance/my-demo-app:latest`: Specifies the image to deploy.

### Verify the Running Container

I checked the container status:

```bash
docker ps
```

I inspected the application logs:

```bash
docker logs my-demo-app
```

To follow the logs continuously:

```bash
docker logs -f my-demo-app
```

---

# Part 4: Configure and Test External Access

## 10. Configure AWS External Access

After starting the application container, I verified that external traffic could reach my EC2 instance.

I opened:

**AWS Console → EC2 → Security Groups → Inbound Rules**

I confirmed that the following rule was configured:

| Setting | Value |
|---|---|
| Type | Custom TCP |
| Protocol | TCP |
| Port | 3000 |
| Source | 0.0.0.0/0 |

This allowed external users to access the application through the EC2 public DNS address.

For production deployments, I would use HTTPS and apply more restrictive network access rules where appropriate.

## 11. Access My Application

After completing the Docker deployment and security group configuration, I tested the application through its public DNS address.

**Application URL:**

http://ec2-54-89-211-135.compute-1.amazonaws.com:3000/

I verified that the application was accessible externally through my EC2 instance.

<badge color="success">Deployment completed</badge>

---

# Part 5: Useful Administration Commands

## 12. Docker Management Commands

These are some of the commands I used to manage my application container.

**List running containers:**

```bash
docker ps
```

**List all containers:**

```bash
docker ps -a
```

**View application logs:**

```bash
docker logs my-demo-app
```

**Stop the application:**

```bash
docker stop my-demo-app
```

**Start the application:**

```bash
docker start my-demo-app
```

**Restart the application:**

```bash
docker restart my-demo-app
```

**Remove the container:**

```bash
docker rm -f my-demo-app
```

**List downloaded images:**

```bash
docker images
```

**Remove a local image:**

```bash
docker rmi mabialachance/my-demo-app:latest
```

**Log out of Docker Hub:**

```bash
docker logout
```

---

# 13. What I Accomplished

Through this project, I successfully:

- Provisioned a Linux-based AWS EC2 instance.
- Connected to a remote server using SSH.
- Installed and configured Docker on Linux.
- Integrated Jenkins with my GitHub repository.
- Configured Jenkins credentials for private Docker Hub authentication.
- Created a Jenkins pipeline job.
- Automated Docker image building and publishing through Jenkins.
- Published versioned Docker images to a private Docker Hub repository.
- Pulled a private Docker image onto my EC2 instance.
- Deployed the application as a running Docker container.
- Configured Docker port mapping.
- Configured AWS security group rules for external access.
- Made my Node.js application accessible over the internet.

# 14. What I Learned

This project helped me develop practical experience in several areas of DevOps:

**CI/CD Automation:** Using Jenkins to automate source code checkout, Docker image building, tagging, and publishing.

**Containerization:** Building, distributing, and running Docker images.

**Private Registry Management:** Managing authentication and retrieving images from a private Docker Hub repository.

**Cloud Infrastructure:** Provisioning and managing AWS EC2 instances.

**Linux Administration:** Connecting to and managing a remote Linux server.

**Networking:** Configuring ports, Docker networking, and AWS security group rules to expose an application externally.

**Application Deployment:** Deploying a containerized Node.js application in a cloud environment.

# 15. Future Improvements

As I continue developing my DevOps skills, I plan to explore:

- Automating deployment to EC2 directly from Jenkins.
- Configuring a custom domain name.
- Implementing HTTPS with SSL/TLS certificates.
- Improving Docker container security.
- Implementing application monitoring and logging.
- Exploring Docker Compose for multi-container deployments.
- Implementing automated rollback and deployment strategies.

# 16. Conclusion

This project allowed me to work through an end-to-end DevOps workflow using GitHub, Jenkins, Docker, Docker Hub, and AWS EC2.

I successfully automated the Docker image build and publishing process using Jenkins, retrieved the private image from Docker Hub, and deployed my application to an AWS EC2 instance.

It gave me valuable hands-on experience connecting CI/CD automation with cloud-based container deployment.

I will continue building on this project as I expand my knowledge of DevOps automation, cloud infrastructure, and container orchestration.
