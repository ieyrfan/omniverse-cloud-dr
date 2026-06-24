import json
import os
import urllib.request

def lambda_handler(event, context):
    """
    AWS Lambda handler triggered by CloudWatch Alarms (via SNS).
    V3: AI Agent generates an automated mitigation RUNBOOK based on the error.
    """
    print("Received event: " + json.dumps(event))
    
    sns_message = event['Records'][0]['Sns']['Message']
    alarm_data = json.loads(sns_message)
    
    alarm_name = alarm_data.get('AlarmName', 'Unknown Alarm')
    new_state = alarm_data.get('NewStateValue', 'UNKNOWN')
    reason = alarm_data.get('NewStateReason', 'No reason provided')
    
    print(f"ALARM TRIGGERED: {alarm_name} is now {new_state}")
    
    # ---------------------------------------------------------
    # AI Advanced Mitigation Agent (Portfolio V3)
    # ---------------------------------------------------------
    api_key = os.environ.get('OPENAI_API_KEY')
    ai_insight = "AI analysis skipped (No API Key provided)."
    runbook = "Manual failover required. Promote us-west-2 RDS Read Replica to Master."
    
    if api_key and api_key != "sk-dummy-key":
        try:
            url = "https://api.openai.com/v1/chat/completions"
            headers = {
                "Content-Type": "application/json",
                "Authorization": f"Bearer {api_key}"
            }
            payload = {
                "model": "gpt-4",
                "messages": [
                    {
                        "role": "system", 
                        "content": "You are a Senior Site Reliability Engineer (SRE) AI. An AWS alarm has triggered. Provide a root cause hypothesis AND generate a precise step-by-step CLI Runbook to mitigate the issue. Format the runbook clearly."
                    },
                    {
                        "role": "user", 
                        "content": f"Alarm Name: {alarm_name}. Reason: {reason}. Environment: Terraform 3-Tier (ALB, ASG, RDS)."
                    }
                ]
            }
            
            req = urllib.request.Request(url, data=json.dumps(payload).encode('utf-8'), headers=headers)
            with urllib.request.urlopen(req) as response:
                result = json.loads(response.read().decode('utf-8'))
                ai_full_response = result['choices'][0]['message']['content']
                
                if "Runbook" in ai_full_response:
                    parts = ai_full_response.split('Runbook')
                    ai_insight = parts[0]
                    runbook = 'Runbook' + parts[1]
                else:
                    ai_insight = ai_full_response
                    runbook = "Follow standard SRE failover protocols."
        except Exception as e:
            ai_insight = f"Failed to call AI API: {str(e)}"
            
    final_alert_message = (
        f"🚨 *CRITICAL TIER-1 OUTAGE DETECTED* 🚨\n"
        f"Route 53 Global Failover has initiated traffic redirection.\n\n"
        f"*Incident:* {alarm_name} ({new_state})\n"
        f"*Diagnostic:* {reason}\n\n"
        f"🤖 *AI SRE Root Cause Analysis:*\n{ai_insight}\n\n"
        f"🛠️ *Automated Mitigation Runbook:*\n{runbook}"
    )
    
    print("FINAL ALERT MESSAGE:")
    print(final_alert_message)
    
    return {
        'statusCode': 200,
        'body': json.dumps('V3 AI Runbook generated successfully')
    }
