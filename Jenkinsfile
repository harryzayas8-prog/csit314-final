pipeline {
    agent any
    tools { maven 'maven3' }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }
        stage('Build JAR') {
            steps {
                sh 'mvn -B clean package'
            }
            post {
                success {
                    archiveArtifacts artifacts: 'target/*.jar', fingerprint: true
                }
            }
        }
        stage('Push to Nexus') {
            steps {
                withCredentials([usernamePassword(credentialsId: 'nexus-creds',
                        usernameVariable: 'NEXUS_USER', passwordVariable: 'NEXUS_PASS')]) {
                    sh '''
                        echo "Nexus login check:"
                        curl -s -o /dev/null -w "%{http_code}\n" -u "$NEXUS_USER:$NEXUS_PASS" http://nexus:8081/service/rest/v1/security/users
                        cat > settings.xml <<EOF
<settings><servers>
<server><id>nexus-releases</id><username>$NEXUS_USER</username><password>$NEXUS_PASS</password></server>
<server><id>nexus-snapshots</id><username>$NEXUS_USER</username><password>$NEXUS_PASS</password></server>
</servers></settings>
EOF
                        mvn -B deploy -DskipTests -s settings.xml
                    '''
                }
            }
        }
    }
}
