from tasks import add_task, list_tasks, update_task, delete_task

if __name__ == "__main__":
    # Add a sample task
    add_task("Finish project", "Complete the DynamoDB Task Tracker project")

    # List all tasks
    print("\nAll tasks:")
    list_tasks()
