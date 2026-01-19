import boto3
import uuid

# Connect to DynamoDB
dynamodb = boto3.resource('dynamodb', region_name='us-east-2')  # change region if needed
table = dynamodb.Table('TaskTracker')

def add_task(title, description):
    task_id = str(uuid.uuid4())
    table.put_item(
        Item={
            'TaskID': task_id,
            'Title': title,
            'Description': description,
            'Status': 'Pending'
        }
    )
    print(f"Task added: {title} (ID: {task_id})")

def list_tasks():
    response = table.scan()
    if not response['Items']:
        print("No tasks found.")
    for task in response['Items']:
        print(task)

def update_task(task_id, status):
    table.update_item(
        Key={'TaskID': task_id},
        UpdateExpression='SET #s = :val1',
        ExpressionAttributeNames={'#s': 'Status'},
        ExpressionAttributeValues={':val1': status}
    )
    print(f"Task {task_id} updated to {status}")

def delete_task(task_id):
    table.delete_item(Key={'TaskID': task_id})
    print(f"Task {task_id} deleted")
