import {useEffect, useState} from 'react';

function App() {
  const [healthStatus, setHealthStatus] = useState('Checking backend health...');
  const[timeStamp, setTimestamp] = useState<number | null>(0);

  useEffect(() => {
    fetch("http://localhost:5207/api/health")
    .then((response) => {
      if (!response.ok) {
        throw new Error("Backend request failed");
      }

      return response.json();
    })
    .then((data) => {
      setHealthStatus(data.status);
      setTimestamp(data.timestamp);
    })
    .catch((error) => {
      console.error(error);
      setHealthStatus("Backend unavailable");
    });
  }, []);

  return (
    <div>
      <h1>AI SQL Analyst</h1>
      <p>Health Status: {healthStatus}</p>
      <p>Timestamp: {timeStamp}</p>
    </div>
  );
}

export default App;