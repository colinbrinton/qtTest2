#include "patientmodel.h"
#include <QDebug>

PatientModel::PatientModel(QObject *parent)
    : QObject(parent)
{
}

QString PatientModel::firstName() const
{
    return QString::fromStdString(m_data.firstName());
}

void PatientModel::setFirstName(const QString &value)
{
    if (firstName() != value) {
        m_data.setFirstName(value.toStdString());
        emit firstNameChanged();
    }
}

QString PatientModel::lastName() const
{
    return QString::fromStdString(m_data.lastName());
}

void PatientModel::setLastName(const QString &value)
{
    if (lastName() != value) {
        m_data.setLastName(value.toStdString());
        emit lastNameChanged();
    }
}

QString PatientModel::dateOfBirth() const
{
    return QString::fromStdString(m_data.dateOfBirth());
}

void PatientModel::setDateOfBirth(const QString &value)
{
    if (dateOfBirth() != value) {
        m_data.setDateOfBirth(value.toStdString());
        emit dateOfBirthChanged();
    }
}

void PatientModel::save()
{
    qDebug() << "Patient saved:"
             << "Name:" << firstName() << lastName()
             << "DOB:" << dateOfBirth();
    emit saved();
}

void PatientModel::clear()
{
    setFirstName(QString());
    setLastName(QString());
    setDateOfBirth(QString());
}

PatientData &PatientModel::data()
{
    return m_data;
}

const PatientData &PatientModel::data() const
{
    return m_data;
}
