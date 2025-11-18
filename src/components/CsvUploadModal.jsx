import React, { useState, useCallback } from 'react';
import Papa from 'papaparse';
import { supabase } from '../supabaseClient';
import './CsvUploadModal.css';

// A flexible date parsing function to handle various common date formats.
const parseAndFormatDate = (dateString) => {
  if (!dateString) {
    return null;
  }

  // Attempt to parse the "DD/MM/YYYY HH:MI" format.
  // This regex looks for two digits, a slash, two digits, a slash, four digits, a space, and then the time.
  const customFormatMatch = dateString.match(/(\d{1,2})\/(\d{1,2})\/(\d{4}) (\d{1,2}):(\d{2})/);
  if (customFormatMatch) {
    const [_, day, month, year, hour, minute] = customFormatMatch;
    // In JavaScript, months are 0-indexed (0=Jan, 1=Feb, etc.), so we subtract 1.
    const formattedDate = new Date(year, month - 1, day, hour, minute);
    // Return the date in the standard ISO 8601 format that databases love.
    if (!isNaN(formattedDate.getTime())) {
        return formattedDate.toISOString();
    }
  }

  // If the custom format fails, try parsing it directly.
  // This will handle standard formats like ISO 8601 ("YYYY-MM-DDTHH:mm:ss.sssZ").
  const directDate = new Date(dateString);
  if (!isNaN(directDate.getTime())) {
    return directDate.toISOString();
  }

  // If all parsing attempts fail, return null.
  return null;
};


const CsvUploadModal = ({ isOpen, onClose }) => {
  const [file, setFile] = useState(null);
  const [error, setError] = useState('');
  const [uploading, setUploading] = useState(false);
  const [uploadSuccess, setUploadSuccess] = useState(false);

  const handleFileChange = (e) => {
    setFile(e.target.files[0]);
    setError('');
    setUploadSuccess(false);
  };

  const handleUpload = useCallback(async () => {
    if (!file) {
      setError('Please select a file to upload.');
      return;
    }

    setUploading(true);
    setError('');
    setUploadSuccess(false);

    Papa.parse(file, {
      header: true,
      skipEmptyLines: true,
      transformHeader: header => header.trim().replace(/ /g, '_'),
      complete: async (results) => {
        const parsedData = results.data;
        console.log('Parsed CSV Data:', parsedData);

        if (!parsedData || parsedData.length === 0) {
          setError('CSV file is empty or could not be parsed.');
          setUploading(false);
          return;
        }

        try {
          // Convert row data into the format expected by Supabase.
          const dataToInsert = parsedData.map((row, index) => {
            // Use our new function to parse and format the date/time fields.
            const transactionTime = parseAndFormatDate(row.Transaction_Completed_Date_Time);
            const performanceTime = parseAndFormatDate(row.Performance_Date_Time);

            // Add validation to catch unparseable dates and provide a helpful error message.
            if (!transactionTime) {
                throw new Error(`Invalid or unrecognized date format for 'Transaction_Completed_Date_Time' in row ${index + 2} of your CSV.`);
            }
             if (!performanceTime) {
                throw new Error(`Invalid or unrecognized date format for 'Performance_Date_Time' in row ${index + 2} of your CSV.`);
            }

            return {
              transaction_completed_date_time: transactionTime,
              performance_date_time: performanceTime,
              // We also try to parse other potential date fields.
              transaction_completed_at: parseAndFormatDate(row.Transaction_Completed_At),
              event_name: row.Event_Name,
              channel_name: row.Channel_Name,
              price_band_name: row.Price_Band_Name,
              performance_start_time: row.Performance_Start_Time,
              // Ensure numeric fields are correctly parsed, defaulting to 0 if the value is missing or invalid.
              sold_tickets: parseInt(row.Sold_Tickets, 10) || 0,
              comp_tickets: parseInt(row.Comp_Tickets, 10) || 0,
              sold_gross_value: parseFloat(row.Sold_Gross_Value) || 0,
            };
          });

          const { error: insertError } = await supabase
            .from('sales')
            .insert(dataToInsert, { returning: 'minimal' });

          setUploading(false);

          if (insertError) {
            console.error('Error inserting data:', insertError);
            setError(`Error inserting data: ${insertError.message}`);
          } else {
            console.log('Successfully uploaded data to Supabase');
            setUploadSuccess(true);
            setFile(null);
            setTimeout(() => {
              onClose();
              setUploadSuccess(false);
            }, 2000);
          }
        } catch(e) {
            // Catch any errors from our data mapping and display them to the user.
            setError(`Data processing error: ${e.message}`);
            setUploading(false);
        }
      },
      error: (err) => {
        setError(`CSV parsing error: ${err.message}`);
        setUploading(false);
      }
    });
  }, [file, onClose]);

  if (!isOpen) return null;

  return (
    <div className="modal-overlay">
      <div className="modal-content">
        <h2>Upload Sales Data</h2>
        <p>Upload a CSV file with sales data to populate the database.</p>
        
        <div className="upload-area">
          <input type="file" id="csv-upload" accept=".csv" onChange={handleFileChange} className="file-input" />
          <label htmlFor="csv-upload" className="file-label">
            {file ? file.name : 'Choose a .csv file'}
          </label>
        </div>

        {error && <p className="error-message">{error}</p>}
        {uploadSuccess && <p className="success-message">Upload successful!</p>}

        <div className="modal-actions">
          <button onClick={onClose} disabled={uploading} className="button-secondary">Cancel</button>
          <button onClick={handleUpload} disabled={uploading || !file} className="button-primary">
            {uploading ? 'Uploading...' : 'Upload Data'}
          </button>
        </div>
      </div>
    </div>
  );
};

export default CsvUploadModal;
