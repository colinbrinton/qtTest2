#ifndef PATIENTDATA_H
#define PATIENTDATA_H

#include <string>

class PatientData
{
public:
    PatientData() = default;

    const std::string &firstName() const { return m_firstName; }
    void setFirstName(const std::string &value) { m_firstName = value; }

    const std::string &lastName() const { return m_lastName; }
    void setLastName(const std::string &value) { m_lastName = value; }

    const std::string &dateOfBirth() const { return m_dateOfBirth; }
    void setDateOfBirth(const std::string &value) { m_dateOfBirth = value; }

    void clear()
    {
        m_firstName.clear();
        m_lastName.clear();
        m_dateOfBirth.clear();
    }

private:
    std::string m_firstName;
    std::string m_lastName;
    std::string m_dateOfBirth;
};

#endif // PATIENTDATA_H
