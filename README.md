# Retail Banking Fake Service AMIs

This lab uses HashiCorp Packer to build three Amazon Linux 2023 x86_64 AMIs in Tokyo (`ap-northeast-1`). Each AMI includes Docker and the same versioned Fake Service image, `nicholasjackson/fake-service:v0.26.2`. The Packer template and provisioning script are shared by all three builds.

| Service | EC2 port | Container port | Test result |
| --- | ---: | ---: | --- |
| Customer Profile | 9091 | 9090 | HTTP 200 |
| Account | 9092 | 9090 | HTTP 200 |
| Statement | 9093 | 9090 | HTTP 200 |

## Build

Install Packer and configure AWS credentials for a lab account. Use a public build subnet in Tokyo with internet access for package installation and the Docker Hub pull.

Create a local `variables.pkrvars.hcl` in the project directory:

```hcl
build_subnet_id = "subnet-REPLACE_ME"
service_name    = "customer-profile"
service_port    = 9091
```

```bash
packer init .
packer validate -var-file=variables.pkrvars.hcl .
packer build -var-file=variables.pkrvars.hcl .
packer build -var-file=variables.pkrvars.hcl -var 'service_name=account' -var 'service_port=9092' .
packer build -var-file=variables.pkrvars.hcl -var 'service_name=statement' -var 'service_port=9093' .
```

## Verify

Launch one EC2 instance per AMI. On each instance, run `sudo docker ps` to verify that Fake Service starts at boot. Run `curl -fsS http://127.0.0.1:9091/` on Customer Profile, with port `9092` for Account and `9093` for Statement.

For the end-to-end demo, configure `UPSTREAM_URIS` in the running deployment. Set Customer Profile to the Account instance's private address on port 9092 and Account to the Statement instance's private address on port 9093. Allow each inbound port from its calling instance. These upstream settings belong to the test deployment and are configured after launching from the AMIs.

Open the Customer Profile UI over an SSH tunnel:

```bash
ssh -N -i /path/to/key.pem -L 9091:127.0.0.1:9091 ec2-user@CUSTOMER_PUBLIC_IP
```

Visit [http://localhost:9091/ui/](http://localhost:9091/ui/). The verified lab graph showed Customer Profile â Account â Statement with HTTP 200 at each service.