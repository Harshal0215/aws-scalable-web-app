
set -e

dnf install -y nginx || yum install -y nginx

INSTANCE_ID=$(curl -s http://169.254.169.254/latest/meta-data/instance-id)
AZ=$(curl -s http://169.254.169.254/latest/meta-data/placement/availability-zone)

cat > /usr/share/nginx/html/index.html <<HTML
<!DOCTYPE html>
<html>
<head><title>Scalable Web App Demo</title></head>
<body style="font-family: sans-serif; text-align: center; margin-top: 100px;">
  <h1>Hello from the Auto Scaling Group</h1>
  <p>Instance ID: <strong>${INSTANCE_ID}</strong></p>
  <p>Availability Zone: <strong>${AZ}</strong></p>
</body>
</html>
HTML

systemctl enable nginx
systemctl start nginx
