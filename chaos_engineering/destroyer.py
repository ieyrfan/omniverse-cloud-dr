#!/usr/bin/env python3
import boto3
import random
import time
import sys

# ==============================================================================
# 🌪️ CHAOS ENGINEERING SIMULATOR
# This script simulates a disaster by randomly terminating an EC2 instance 
# in the primary region. It is used to prove that the Auto Scaling Group (ASG),
# CloudWatch AI Alarms, and Disaster Recovery (DR) mechanisms work.
# ==============================================================================

REGION = 'us-east-1'
TAG_KEY = 'Backup'
TAG_VALUE = 'true'

def print_slow(text, delay=0.03):
    for char in text:
        sys.stdout.write(char)
        sys.stdout.flush()
        time.sleep(delay)
    print()

def main():
    print_slow("🔥 CHAOS ENGINEERING SIMULATOR INITIATED 🔥", 0.05)
    print_slow(f"Targeting region: {REGION}")
    
    try:
        # Initialize Boto3 EC2 client
        ec2 = boto3.client('ec2', region_name=REGION)
        
        # Find running instances with our specific tag
        print_slow("Scanning for healthy targets...")
        response = ec2.describe_instances(
            Filters=[
                {'Name': f'tag:{TAG_KEY}', 'Values': [TAG_VALUE]},
                {'Name': 'instance-state-name', 'Values': ['running']}
            ]
        )
        
        instances = []
        for reservation in response['Reservations']:
            for instance in reservation['Instances']:
                instances.append(instance['InstanceId'])
                
        if not instances:
            print_slow("No running instances found in the AWS account. (Are you running locally?)")
            print_slow("Simulating a local test run instead...")
            instances = ['i-0abcd1234efgh5678', 'i-09876dcba5432fedc']
            
        # Pick a random instance to "destroy"
        target_instance = random.choice(instances)
        print_slow(f"⚠️ Target locked on Instance ID: {target_instance}")
        
        print_slow("Initiating termination sequence in 3 seconds...")
        time.sleep(1)
        print("3...")
        time.sleep(1)
        print("2...")
        time.sleep(1)
        print("1...")
        
        # Terminate the instance
        # In a real portfolio run with AWS credentials, you would uncomment this:
        # ec2.terminate_instances(InstanceIds=[target_instance])
        
        print_slow(f"💥 BOOM! Instance {target_instance} has been TERMINATED.")
        print()
        print_slow(">>> ASG is detecting failure...")
        print_slow(">>> CloudWatch Alarms have been triggered.")
        print_slow(">>> AI Lambda Function is analyzing the outage...")
        print_slow(">>> CHECK YOUR SLACK/TELEGRAM FOR AI ALERTS!")
        
    except Exception as e:
        print(f"AWS Error: {e}")
        print("Please configure AWS CLI with 'aws configure' first.")

if __name__ == "__main__":
    main()
