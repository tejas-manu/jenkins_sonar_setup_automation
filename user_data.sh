#!/bin/bash

# Update system packages and install prerequisites
sudo apt-get update -y
sudo apt-get install -y fontconfig openjdk-21-jre wget unzip

# --- Install Jenkins ---
echo "Installing Jenkins..."
sudo wget -O /etc/apt/keyrings/jenkins-keyring.asc https://pkg.jenkins.io/debian-stable/jenkins.io-2023.key
echo "deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" | sudo tee /etc/apt/sources.list.d/jenkins.list > /dev/null
sudo apt-get update -y
sudo apt-get install -y jenkins

# Start and enable the Jenkins service
sudo systemctl enable jenkins
sudo systemctl start jenkins

# --- Install SonarQube ---
echo "Installing SonarQube..."
SONARQUBE_VERSION="25.6.0.109173"
SONARQUBE_HOME="/opt/sonarqube"

# Create a dedicated user for SonarQube
adduser --system --home $SONARQUBE_HOME --disabled-login --disabled-password --quiet sonarqube

# Download and unzip SonarQube distribution
wget https://binaries.sonarsource.com/Distribution/sonarqube/sonarqube-${SONARQUBE_VERSION}.zip
unzip sonarqube-${SONARQUBE_VERSION}.zip
sudo mv sonarqube-${SONARQUBE_VERSION} $SONARQUBE_HOME

# Change ownership to the sonarqube user and set permissions
sudo chown -R sonarqube:sonarqube $SONARQUBE_HOME
sudo chmod -R 775 $SONARQUBE_HOME

# Configure SonarQube to listen on all interfaces
sudo sed -i 's/#sonar.web.host=127.0.0.1/sonar.web.host=0.0.0.0/' $SONARQUBE_HOME/conf/sonar.properties

# Start SonarQube service as the new user
sudo -u sonarqube /opt/sonarqube/bin/linux-x86-64/sonar.sh start

# Wait for SonarQube to start (optional but helpful)
sleep 60

echo "Jenkins and SonarQube services should be starting up. Please allow a few minutes for them to be fully available."