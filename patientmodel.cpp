#include "patientmodel.h"
#include <QDebug>

PatientModel::PatientModel(QObject *parent)
    : QObject(parent)
{
}

QString PatientModel::firstName() const
{
    return m_firstName;
}

void PatientModel::setFirstName(const QString &value)
{
    if (m_firstName != value) {
        m_firstName = value;
        emit firstNameChanged();
    }
}

QString PatientModel::lastName() const
{
    return m_lastName;
}

void PatientModel::setLastName(const QString &value)
{
    if (m_lastName != value) {
        m_lastName = value;
        emit lastNameChanged();
    }
}

QString PatientModel::dateOfBirth() const
{
    return m_dateOfBirth;
}

void PatientModel::setDateOfBirth(const QString &value)
{
    if (m_dateOfBirth != value) {
        m_dateOfBirth = value;
        emit dateOfBirthChanged();
    }
}

void PatientModel::save()
{
    qDebug() << "Patient saved:"
             << "Name:" << m_firstName << m_lastName
             << "DOB:" << m_dateOfBirth;
    emit saved();
}

void PatientModel::clear()
{
    setFirstName(QString());
    setLastName(QString());
    setDateOfBirth(QString());
}
