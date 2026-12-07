#!/bin/bash
set -e

dnf install -y httpd

systemctl enable httpd
systemctl start httpd

cat > /var/www/html/index.html <<EOF
<html>
<head>
    <title>Terraform Assignment</title>
</head>
<body>
    <h1>Terraform Assignment</h1>
    <h2>Hello from $(hostname -f)</h2>
    <p>This web server was provisioned using Terraform.</p>
</body>
</html>
EOF