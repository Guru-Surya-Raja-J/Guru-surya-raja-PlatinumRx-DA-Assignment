def remove_duplicates(input_string):
    unique_string = ""
    
    # Loop through each character in the input 
    for char in input_string:
        # Check if character is already in our result string
        if char not in unique_string:
            unique_string += char
            
    return unique_string

# Example Usage
test_str = "programming"
result = remove_duplicates(test_str)

print(f"Original String: {test_str}")
print(f"Unique String: {result}")