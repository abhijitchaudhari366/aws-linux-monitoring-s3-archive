# AWS Linux Monitoring and S3 Archival Platform

## Project Overview

A hands-on AWS infrastructure project that monitors an Amazon Linux 2023 EC2 instance, publishes system metrics to Amazon CloudWatch, sends alert notifications through Amazon SNS, and automatically archives health reports and logs to Amazon S3.

The solution combines Linux administration, Bash scripting, AWS IAM, CloudWatch monitoring, alerting, scheduled automation and S3 storage.

## Architecture

```mermaid
flowchart TB
    subgraph EC2["Amazon EC2 - Amazon Linux 2023"]
        CRON["Cron - Every 15 minutes"]
        PIPE["Monitoring Pipeline"]
        HC["Bash Health Check"]
        FILES["Reports and Logs"]
        AGENT["CloudWatch Agent"]
        CRON --> PIPE
        PIPE --> HC
        HC --> FILES
    end

    IAM["EC2 IAM Role"]
    CW["Amazon CloudWatch"]
    ALARMS["CloudWatch Alarms"]
    SNS["Amazon SNS"]
    S3["Amazon S3 Archive"]

    IAM -.-> EC2
    AGENT -->|"Memory and disk metrics"| CW
    EC2 -->|"Native CPU metric"| CW
    PIPE -->|"AWS CLI sync"| S3
    CW --> ALARMS
    ALARMS --> SNS
```

## AWS Services Used

- **Amazon EC2:** Hosts the Linux monitoring platform.
- **AWS IAM:** Provides temporary role-based permissions.
- **Amazon CloudWatch:** Collects metrics and evaluates alarms.
- **CloudWatch Agent:** Publishes memory and disk metrics.
- **Amazon SNS:** Sends alarm email notifications.
- **Amazon S3:** Stores health reports and execution logs.

## Monitoring Metrics

- **CPUUtilization:** Native EC2 metric.
- **mem_used_percent:** CloudWatch Agent memory metric.
- **disk_used_percent:** CloudWatch Agent filesystem metric.

## CloudWatch Alarms

| Alarm | Threshold | Evaluation |
|---|---|---|
| Linux-CPU-High-Usage | Above 80% | 5 minutes, 1 of 1 |
| Linux-Memory-High-Usage | Above 80% | 5 minutes, 1 of 1 |
| Linux-Root-Disk-High-Usage | Above 80% | 5 minutes, 1 of 1 |

All three alarms are configured to send notifications through Amazon SNS.

## Project Workflow

1. Cron triggers the monitoring pipeline every 15 minutes.
2. The health-check script collects CPU, memory, disk, inode and system information.
3. Health reports are stored locally.
4. The CloudWatch Agent publishes memory and disk metrics.
5. EC2 publishes native CPU utilization metrics.
6. CloudWatch alarms evaluate configured thresholds.
7. SNS sends email notifications when alarm actions are triggered.
8. The archival script synchronizes reports and logs to S3.

## Security Controls

- EC2 uses an IAM role with temporary credentials.
- S3 access is restricted through a custom IAM policy.
- S3 Block Public Access is enabled.
- S3 default encryption uses SSE-S3.
- S3 Object Ownership is configured as bucket owner enforced.
- SSH access is restricted to a trusted source IP.
- AWS credentials and private keys must never be committed to GitHub.

## Validation and Testing

- CloudWatch Agent service status verified as running and enabled.
- Memory and disk metrics verified in CloudWatch.
- CPU, memory and root disk alarms verified.
- SNS email notification successfully tested.
- EC2 IAM role identity verified using AWS STS.
- S3 access verified from EC2.
- Bash scripts passed syntax validation.
- Cron execution successfully generated reports and synchronized them to S3.

## Repository Structure

```text
linux-monitoring/
├── config/
│   └── aws.env.example
├── docs/
│   └── architecture.mmd
├── logs/
├── reports/
├── scripts/
│   ├── server_health_check.sh
│   ├── s3_archive.sh
│   └── run_monitoring_pipeline.sh
└── README.md
```

## Running the Pipeline

```bash
./scripts/run_monitoring_pipeline.sh
```

View execution logs:

```bash
tail -n 30 monitoring_pipeline.log
```

## Future Enhancements

- Terraform infrastructure provisioning.
- Ansible configuration management.
- AWS Systems Manager automation.
- EventBridge-based automation.
- Improved error handling and centralized logging.

These are planned enhancements, not completed features.

## Cost Considerations

EC2, EBS, CloudWatch custom metrics and alarms, SNS and S3 may incur AWS charges. Monitor actual usage. A billing budget alert is not a spending limit.

## Project Outcome

Demonstrates practical integration of Linux administration, Bash automation, AWS IAM, CloudWatch monitoring, SNS notifications, scheduled execution and S3 archival.


## Setup and Configuration

Clone the repository and enter the project directory:

`git clone https://github.com/abhijitchaudhari366/aws-linux-monitoring-s3-archive.git`
`cd aws-linux-monitoring-s3-archive`

Create your local configuration using the example file:

`cp config/aws.env.example config/aws.env`

Replace YOUR_BUCKET_NAME with your S3 bucket name in config/aws.env. The EC2 instance must have an IAM role with the required S3 permissions and AWS CLI installed.

Run the monitoring pipeline:

`chmod +x scripts/*.sh`
`./scripts/run_monitoring_pipeline.sh`

The actual config/aws.env file is excluded from Git. Never commit AWS credentials or private configuration.
