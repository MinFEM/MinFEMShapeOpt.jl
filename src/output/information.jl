"""
$(TYPEDSIGNATURES)

Writes header for information file that contains the start date and time in UTC.
"""
function write_information_header(fileName::String)
    date = now(Dates.UTC)
    sd = Dates.format(date, "e. dd u yyyy, HH:MM:SS")
    
    open(fileName * ".txt", "w") do file
        write(file, "Computation started $sd UTC\n")
    end
end

"""
$(TYPEDSIGNATURES)

Writes line for information file with given message,
e.g., used when one optimization cycle is completed.
"""
function write_information_line(msg::String, fileName::String)
    open(fileName * ".txt", "a") do file
        write(file, msg, "\n")
    end
end

"""
$(TYPEDSIGNATURES)

Writes date and time in UTC to information file when an optimization is completed.
"""
function write_information_completion(fileName::String)
    date = now(Dates.UTC)
    sd = Dates.format(date, "e. dd u yyyy, HH:MM:SS")
    
    open(fileName * ".txt", "a") do file
        write(file, "Computation completed $sd UTC\n")
    end
end
