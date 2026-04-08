def convert_minutes(total_minutes):
    # Floor division to get the whole number of hours
    hours = total_minutes // 60
    
    # Modulo operator to get the remaining minutes
    minutes = total_minutes % 60
    
    # Formatting the output string
    hour_unit = "hr" if hours == 1 else "hrs"
    return f"{hours} {hour_unit} {minutes} minutes"

# Testing the examples provided in the assignment [cite: 43, 44]
print(f"130 minutes becomes: {convert_minutes(130)}")
print(f"110 minutes becomes: {convert_minutes(110)}")

# Optional: Allow user input for the recording
user_input = int(input("Enter minutes: "))
print(convert_minutes(user_input))